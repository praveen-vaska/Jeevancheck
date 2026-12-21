from fastapi import APIRouter, Depends, Query, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.core.exceptions import AppError
from app.database.session import get_db
from app.models.db_models import IngredientModel

router = APIRouter(prefix="/ingredients", tags=["ingredients"])


@router.get("")
def list_ingredients(
    q: str | None = None,
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
):
    rows = db.scalars(select(IngredientModel).offset(offset).limit(limit)).all()
    if q:
        needle = q.strip().lower()
        rows = [
            r
            for r in rows
            if needle in r.name.lower()
            or any(needle in str(a).lower() for a in (r.aliases or []))
        ]
    return [
        {
            "id": r.id,
            "name": r.name,
            "aliases": r.aliases,
            "purpose": r.purpose,
            "categories": r.categories,
            "simple_explanation": r.simple_explanation,
            "evidence": r.evidence,
            "allergen_relevance": r.allergen_relevance,
            "considerations": r.considerations,
            "sources": r.sources,
        }
        for r in rows
    ]


@router.get("/{ingredient_id}")
def get_ingredient(ingredient_id: str, db: Session = Depends(get_db)):
    row = db.get(IngredientModel, ingredient_id)
    if row is None:
        raise AppError(
            status_code=status.HTTP_404_NOT_FOUND,
            code="ingredient_not_found",
            message="Ingredient not found.",
        )
    return {
        "id": row.id,
        "name": row.name,
        "aliases": row.aliases,
        "purpose": row.purpose,
        "categories": row.categories,
        "simple_explanation": row.simple_explanation,
        "evidence": row.evidence,
        "allergen_relevance": row.allergen_relevance,
        "considerations": row.considerations,
        "sources": row.sources,
    }
