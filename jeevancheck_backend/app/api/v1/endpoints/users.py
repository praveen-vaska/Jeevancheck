from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.core.security import AuthenticatedUser, get_current_user
from app.database.session import get_db
from app.models.db_models import UserModel
from app.schemas.contracts import UserProfileResponse, UserProfileUpdate

router = APIRouter(prefix="/users", tags=["users"])


def _get_or_create_user(db: Session, auth_user: AuthenticatedUser) -> UserModel:
    user = db.get(UserModel, auth_user.uid)
    if user is None:
        user = UserModel(
            id=auth_user.uid,
            email=auth_user.email,
            name=auth_user.name,
        )
        db.add(user)
        db.commit()
        db.refresh(user)
    return user


@router.get("/me", response_model=UserProfileResponse)
def get_me(
    auth_user: AuthenticatedUser = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    user = _get_or_create_user(db, auth_user)
    return UserProfileResponse(
        id=user.id,
        email=user.email,
        name=user.name,
        phone=user.phone,
        country=user.country,
        preferred_language=user.preferred_language,
    )


@router.put("/me", response_model=UserProfileResponse)
def update_me(
    payload: UserProfileUpdate,
    auth_user: AuthenticatedUser = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    user = _get_or_create_user(db, auth_user)
    if payload.name is not None:
        user.name = payload.name
    if payload.phone is not None:
        user.phone = payload.phone
    if payload.country is not None:
        user.country = payload.country
    if payload.preferred_language is not None:
        user.preferred_language = payload.preferred_language
    db.commit()
    db.refresh(user)
    return UserProfileResponse(
        id=user.id,
        email=user.email,
        name=user.name,
        phone=user.phone,
        country=user.country,
        preferred_language=user.preferred_language,
    )


@router.delete("/me")
def delete_me(
    auth_user: AuthenticatedUser = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    user = db.get(UserModel, auth_user.uid)
    if user is not None:
        db.delete(user)
        db.commit()
    return {"deleted": True}
