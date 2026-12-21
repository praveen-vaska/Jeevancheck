from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session

from app.api.v1.endpoints.users import _get_or_create_user
from app.core.config import Settings, get_settings
from app.core.exceptions import AppError
from app.core.security import AuthenticatedUser, get_current_user
from app.database.session import get_db
from app.models.db_models import AnalysisRecordModel
from app.schemas.contracts import AIAnalysisOutput, AnalysisInput
from app.services.ai.analyzer import run_product_analysis

router = APIRouter(prefix="/analysis", tags=["analysis"])


@router.post("", response_model=AIAnalysisOutput)
async def analyze_product(
    payload: AnalysisInput,
    auth_user: AuthenticatedUser = Depends(get_current_user),
    settings: Settings = Depends(get_settings),
    db: Session = Depends(get_db),
):
    _get_or_create_user(db, auth_user)
    result = await run_product_analysis(payload=payload, settings=settings)

    record = AnalysisRecordModel(
        id=result.id,
        user_id=auth_user.uid,
        product_id=payload.product_id or "",
        product_name=result.product_name,
        verdict=result.verdict,
        payload=result.model_dump(),
    )
    db.add(record)
    db.commit()
    return result


@router.get("/{analysis_id}", response_model=AIAnalysisOutput)
def get_analysis(
    analysis_id: str,
    auth_user: AuthenticatedUser = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    record = db.get(AnalysisRecordModel, analysis_id)
    if record is None or record.user_id != auth_user.uid:
        raise AppError(
            status_code=status.HTTP_404_NOT_FOUND,
            code="analysis_not_found",
            message="Analysis record not found.",
        )
    return AIAnalysisOutput(**record.payload)
