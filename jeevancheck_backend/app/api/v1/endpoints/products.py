from fastapi import APIRouter, Depends, Query, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.exceptions import AppError
from app.database.session import get_db
from app.models.db_models import ProductModel

router = APIRouter(prefix="/products", tags=["products"])


@router.get("")
def list_products(
    category: str | None = None,
    q: str | None = None,
    limit: int = Query(default=20, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
):
    stmt = select(ProductModel)
    if category:
        stmt = stmt.where(ProductModel.category == category)
    rows = db.scalars(stmt.offset(offset).limit(limit)).all()
    if q:
        needle = q.strip().lower()
        rows = [
            r
            for r in rows
            if needle in r.name.lower() or needle in r.brand.lower()
        ]
    return [
        {
            "id": r.id,
            "name": r.name,
            "brand": r.brand,
            "category": r.category,
            "barcode": r.barcode,
            "summary": r.summary,
            "ingredients": r.ingredients,
            "nutrition": r.nutrition,
            "allergens": r.allergens,
            "data_source": r.data_source,
        }
        for r in rows
    ]


@router.get("/barcode/{barcode}")
def get_by_barcode(barcode: str, db: Session = Depends(get_db)):
    row = db.scalar(select(ProductModel).where(ProductModel.barcode == barcode))
    if row is None:
        raise AppError(
            status_code=status.HTTP_404_NOT_FOUND,
            code="product_not_found",
            message=f"No product matched barcode {barcode}. Scan the package label manually.",
        )
    return {
        "id": row.id,
        "name": row.name,
        "brand": row.brand,
        "category": row.category,
        "barcode": row.barcode,
        "summary": row.summary,
        "ingredients": row.ingredients,
        "nutrition": row.nutrition,
        "allergens": row.allergens,
        "data_source": row.data_source,
    }


@router.get("/{product_id}")
def get_product(product_id: str, db: Session = Depends(get_db)):
    row = db.get(ProductModel, product_id)
    if row is None:
        raise AppError(
            status_code=status.HTTP_404_NOT_FOUND,
            code="product_not_found",
            message="Product not found.",
        )
    return {
        "id": row.id,
        "name": row.name,
        "brand": row.brand,
        "category": row.category,
        "barcode": row.barcode,
        "summary": row.summary,
        "ingredients": row.ingredients,
        "nutrition": row.nutrition,
        "allergens": row.allergens,
        "data_source": row.data_source,
    }
