import uuid
from fastapi import APIRouter, Depends, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.api.v1.endpoints.users import _get_or_create_user
from app.core.exceptions import AppError
from app.core.security import AuthenticatedUser, get_current_user
from app.database.session import get_db
from app.models.db_models import ComplaintModel
from app.schemas.contracts import ComplaintCreateRequest

router = APIRouter(prefix="/complaints", tags=["complaints"])


def _build_draft_text(payload: ComplaintCreateRequest) -> str:
    return (
        "CONSUMER COMPLAINT DRAFT — REQUIRES USER VERIFICATION BEFORE SUBMISSION\n\n"
        f"Subject: Consumer Grievance Regarding {payload.product_name} ({payload.category})\n\n"
        f"Product: {payload.product_name}\n"
        f"Manufacturer / Brand: {payload.manufacturer or 'Verify from package'}\n"
        f"Purchase Date: {payload.purchase_date or 'Verify from receipt'}\n\n"
        f"Issue Summary:\n{payload.description}\n\n"
        "Requested Action:\n"
        "Kindly review this concern, verify package labeling/product quality, and "
        "provide an appropriate resolution (replacement, refund, or clarification).\n\n"
        "Note: Generated with JeevanCheck assistance. Please verify all facts, batch "
        "details, and legal applicability prior to sending."
    )


@router.post("", status_code=status.HTTP_201_CREATED)
def create_complaint(
    payload: ComplaintCreateRequest,
    auth_user: AuthenticatedUser = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    _get_or_create_user(db, auth_user)
    draft_text = _build_draft_text(payload)
    row = ComplaintModel(
        id=f"cmp_{uuid.uuid4().hex[:10]}",
        user_id=auth_user.uid,
        category=payload.category,
        product_name=payload.product_name,
        manufacturer=payload.manufacturer,
        purchase_date=payload.purchase_date,
        description=payload.description,
        generated_draft=draft_text,
    )
    db.add(row)
    db.commit()
    db.refresh(row)
    return {
        "id": row.id,
        "category": row.category,
        "product_name": row.product_name,
        "manufacturer": row.manufacturer,
        "purchase_date": row.purchase_date,
        "description": row.description,
        "generated_draft": row.generated_draft,
        "created_at": row.created_at,
    }


@router.get("")
def list_complaints(
    auth_user: AuthenticatedUser = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    rows = db.scalars(
        select(ComplaintModel)
        .where(ComplaintModel.user_id == auth_user.uid)
        .order_by(ComplaintModel.created_at.desc())
    ).all()
    return [
        {
            "id": r.id,
            "category": r.category,
            "product_name": r.product_name,
            "manufacturer": r.manufacturer,
            "purchase_date": r.purchase_date,
            "generated_draft": r.generated_draft,
            "created_at": r.created_at,
        }
        for r in rows
    ]


@router.get("/{complaint_id}")
def get_complaint(
    complaint_id: str,
    auth_user: AuthenticatedUser = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    row = db.get(ComplaintModel, complaint_id)
    if row is None or row.user_id != auth_user.uid:
        raise AppError(
            status_code=status.HTTP_404_NOT_FOUND,
            code="complaint_not_found",
            message="Complaint draft not found.",
        )
    return {
        "id": row.id,
        "category": row.category,
        "product_name": row.product_name,
        "manufacturer": row.manufacturer,
        "purchase_date": row.purchase_date,
        "description": row.description,
        "generated_draft": row.generated_draft,
        "created_at": row.created_at,
    }
