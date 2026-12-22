import uuid
from fastapi import APIRouter, Depends, Query, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.api.v1.endpoints.users import _get_or_create_user
from app.core.config import Settings, get_settings
from app.core.exceptions import AppError
from app.core.security import AuthenticatedUser, get_current_user
from app.database.session import get_db
from app.models.db_models import ScanRecordModel
from app.schemas.contracts import (
    ScanCreateRequest,
    ScanImageExtractRequest,
    ScanImageExtractResponse,
)
from app.services.ai.analyzer import run_image_label_extraction
from app.services.ai.provider import AIProviderError

router = APIRouter(prefix="/scans", tags=["scans"])


@router.post("/extract-image", response_model=ScanImageExtractResponse)
async def extract_scan_image(
    payload: ScanImageExtractRequest,
    auth_user: AuthenticatedUser = Depends(get_current_user),
    settings: Settings = Depends(get_settings),
):
    try:
        return await run_image_label_extraction(payload=payload, settings=settings)
    except AIProviderError as exc:
        raise AppError(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            code="ai_vision_unavailable",
            message=str(exc),
        ) from exc


@router.post("", status_code=status.HTTP_201_CREATED)
def create_scan(
    payload: ScanCreateRequest,
    auth_user: AuthenticatedUser = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    _get_or_create_user(db, auth_user)
    scan = ScanRecordModel(
        id=f"scan_{uuid.uuid4().hex[:12]}",
        user_id=auth_user.uid,
        product_id=payload.product_id,
        product_name=payload.product_name,
        manufacturer=payload.manufacturer,
        category=payload.category,
        scan_method=payload.scan_method,
        ocr_confidence=payload.ocr_confidence,
        verdict_level=payload.verdict_level,
        raw_label_text=payload.raw_label_text,
        structured_payload=payload.structured_payload,
    )
    db.add(scan)
    db.commit()
    db.refresh(scan)
    return {
        "id": scan.id,
        "product_id": scan.product_id,
        "product_name": scan.product_name,
        "manufacturer": scan.manufacturer,
        "category": scan.category,
        "scan_method": scan.scan_method,
        "ocr_confidence": scan.ocr_confidence,
        "verdict_level": scan.verdict_level,
        "created_at": scan.created_at,
    }


@router.get("")
def list_scans(
    category: str | None = None,
    limit: int = Query(default=20, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    auth_user: AuthenticatedUser = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    stmt = select(ScanRecordModel).where(ScanRecordModel.user_id == auth_user.uid)
    if category:
        stmt = stmt.where(ScanRecordModel.category == category)
    rows = db.scalars(
        stmt.order_by(ScanRecordModel.created_at.desc()).offset(offset).limit(limit)
    ).all()
    return [
        {
            "id": s.id,
            "product_id": s.product_id,
            "product_name": s.product_name,
            "manufacturer": s.manufacturer,
            "category": s.category,
            "scan_method": s.scan_method,
            "ocr_confidence": s.ocr_confidence,
            "verdict_level": s.verdict_level,
            "created_at": s.created_at,
        }
        for s in rows
    ]


@router.get("/{scan_id}")
def get_scan(
    scan_id: str,
    auth_user: AuthenticatedUser = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    scan = db.get(ScanRecordModel, scan_id)
    if scan is None or scan.user_id != auth_user.uid:
        raise AppError(
            status_code=status.HTTP_404_NOT_FOUND,
            code="scan_not_found",
            message="Scan record not found.",
        )
    return {
        "id": scan.id,
        "product_id": scan.product_id,
        "product_name": scan.product_name,
        "manufacturer": scan.manufacturer,
        "category": scan.category,
        "scan_method": scan.scan_method,
        "ocr_confidence": scan.ocr_confidence,
        "verdict_level": scan.verdict_level,
        "structured_payload": scan.structured_payload,
        "created_at": scan.created_at,
    }


@router.delete("/{scan_id}")
def delete_scan(
    scan_id: str,
    auth_user: AuthenticatedUser = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    scan = db.get(ScanRecordModel, scan_id)
    if scan is None or scan.user_id != auth_user.uid:
        raise AppError(
            status_code=status.HTTP_404_NOT_FOUND,
            code="scan_not_found",
            message="Scan record not found.",
        )
    db.delete(scan)
    db.commit()
    return {"deleted": True}
