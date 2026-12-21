from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.security import AuthenticatedUser, get_current_user
from app.database.session import get_db
from app.models.db_models import HealthProfileModel
from app.api.v1.endpoints.users import _get_or_create_user
from app.schemas.contracts import HealthProfilePayload

router = APIRouter(prefix="/health-profile", tags=["health-profile"])


@router.get("", response_model=HealthProfilePayload)
def get_health_profile(
    auth_user: AuthenticatedUser = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    _get_or_create_user(db, auth_user)
    record = db.get(HealthProfileModel, auth_user.uid)
    if record is None:
        return HealthProfilePayload()
    return HealthProfilePayload(
        age_group=record.age_group,
        gender=record.gender,
        country=record.country,
        preferred_language=record.preferred_language,
        dietary_preference=record.dietary_preference,
        has_diabetes=record.has_diabetes,
        has_high_blood_pressure=record.has_high_blood_pressure,
        has_heart_concerns=record.has_heart_concerns,
        has_high_cholesterol=record.has_high_cholesterol,
        is_pregnant_or_nursing=record.is_pregnant_or_nursing,
        has_sensitive_skin=record.has_sensitive_skin,
        allergies=record.allergies or [],
        other_conditions=record.other_conditions or [],
        privacy_consent_accepted=record.privacy_consent_accepted,
    )


@router.put("", response_model=HealthProfilePayload)
def upsert_health_profile(
    payload: HealthProfilePayload,
    auth_user: AuthenticatedUser = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    _get_or_create_user(db, auth_user)
    record = db.get(HealthProfileModel, auth_user.uid)
    if record is None:
        record = HealthProfileModel(user_id=auth_user.uid)
        db.add(record)

    for field, value in payload.model_dump().items():
        setattr(record, field, value)

    db.commit()
    return payload
