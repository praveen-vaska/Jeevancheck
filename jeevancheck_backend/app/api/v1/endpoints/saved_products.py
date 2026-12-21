import uuid
from fastapi import APIRouter, Depends, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.api.v1.endpoints.users import _get_or_create_user
from app.core.exceptions import AppError
from app.core.security import AuthenticatedUser, get_current_user
from app.database.session import get_db
from app.models.db_models import SavedProductModel
from app.schemas.contracts import SavedProductRequest

router = APIRouter(prefix="/saved-products", tags=["saved-products"])


@router.get("")
def list_saved_products(
    auth_user: AuthenticatedUser = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    rows = db.scalars(
        select(SavedProductModel)
        .where(SavedProductModel.user_id == auth_user.uid)
        .order_by(SavedProductModel.last_analyzed_at.desc())
    ).all()
    return [
        {
            "id": r.id,
            "product_id": r.product_id,
            "product_name": r.product_name,
            "category": r.category,
            "last_analyzed_at": r.last_analyzed_at,
        }
        for r in rows
    ]


@router.post("", status_code=status.HTTP_201_CREATED)
def save_product(
    payload: SavedProductRequest,
    auth_user: AuthenticatedUser = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    _get_or_create_user(db, auth_user)
    existing = db.scalar(
        select(SavedProductModel).where(
            SavedProductModel.user_id == auth_user.uid,
            SavedProductModel.product_id == payload.product_id,
        )
    )
    if existing is not None:
        return {
            "id": existing.id,
            "product_id": existing.product_id,
            "product_name": existing.product_name,
            "category": existing.category,
            "last_analyzed_at": existing.last_analyzed_at,
        }

    row = SavedProductModel(
        id=f"saved_{uuid.uuid4().hex[:10]}",
        user_id=auth_user.uid,
        product_id=payload.product_id,
        product_name=payload.product_name,
        category=payload.category,
    )
    db.add(row)
    db.commit()
    db.refresh(row)
    return {
        "id": row.id,
        "product_id": row.product_id,
        "product_name": row.product_name,
        "category": row.category,
        "last_analyzed_at": row.last_analyzed_at,
    }


@router.delete("/{saved_id}")
def delete_saved_product(
    saved_id: str,
    auth_user: AuthenticatedUser = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    row = db.get(SavedProductModel, saved_id)
    if row is None or row.user_id != auth_user.uid:
        raise AppError(
            status_code=status.HTTP_404_NOT_FOUND,
            code="saved_product_not_found",
            message="Saved product not found.",
        )
    db.delete(row)
    db.commit()
    return {"deleted": True}
