from datetime import datetime, timezone
from sqlalchemy import Boolean, DateTime, Float, ForeignKey, JSON, String, Text
from sqlalchemy.orm import Mapped, mapped_column

from app.database.session import Base


def _utcnow() -> datetime:
    return datetime.now(timezone.utc)


class UserModel(Base):
    __tablename__ = "users"

    id: Mapped[str] = mapped_column(String(128), primary_key=True)
    email: Mapped[str] = mapped_column(String(255), index=True, default="")
    name: Mapped[str] = mapped_column(String(255), default="JeevanCheck User")
    phone: Mapped[str] = mapped_column(String(40), default="")
    country: Mapped[str] = mapped_column(String(80), default="India")
    preferred_language: Mapped[str] = mapped_column(String(40), default="English")
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow)


class HealthProfileModel(Base):
    __tablename__ = "health_profiles"

    user_id: Mapped[str] = mapped_column(
        String(128), ForeignKey("users.id", ondelete="CASCADE"), primary_key=True
    )
    age_group: Mapped[str] = mapped_column(String(40), default="adult")
    gender: Mapped[str] = mapped_column(String(40), default="")
    country: Mapped[str] = mapped_column(String(80), default="India")
    preferred_language: Mapped[str] = mapped_column(String(40), default="English")
    dietary_preference: Mapped[str] = mapped_column(String(60), default="vegetarian")
    has_diabetes: Mapped[bool] = mapped_column(Boolean, default=False)
    has_high_blood_pressure: Mapped[bool] = mapped_column(Boolean, default=False)
    has_heart_concerns: Mapped[bool] = mapped_column(Boolean, default=False)
    has_high_cholesterol: Mapped[bool] = mapped_column(Boolean, default=False)
    is_pregnant_or_nursing: Mapped[bool] = mapped_column(Boolean, default=False)
    has_sensitive_skin: Mapped[bool] = mapped_column(Boolean, default=False)
    allergies: Mapped[list] = mapped_column(JSON, default=list)
    other_conditions: Mapped[list] = mapped_column(JSON, default=list)
    privacy_consent_accepted: Mapped[bool] = mapped_column(Boolean, default=True)
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow)


class ProductModel(Base):
    __tablename__ = "products"

    id: Mapped[str] = mapped_column(String(128), primary_key=True)
    name: Mapped[str] = mapped_column(String(255), index=True)
    brand: Mapped[str] = mapped_column(String(255), default="")
    category: Mapped[str] = mapped_column(String(60), index=True, default="food")
    barcode: Mapped[str] = mapped_column(String(64), index=True, default="")
    summary: Mapped[str] = mapped_column(Text, default="")
    ingredients: Mapped[list] = mapped_column(JSON, default=list)
    nutrition: Mapped[dict] = mapped_column(JSON, default=dict)
    allergens: Mapped[list] = mapped_column(JSON, default=list)
    data_source: Mapped[str] = mapped_column(String(128), default="JeevanCheck Database")
    updated_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow)


class IngredientModel(Base):
    __tablename__ = "ingredients"

    id: Mapped[str] = mapped_column(String(128), primary_key=True)
    name: Mapped[str] = mapped_column(String(255), index=True)
    aliases: Mapped[list] = mapped_column(JSON, default=list)
    purpose: Mapped[str] = mapped_column(String(255), default="")
    categories: Mapped[list] = mapped_column(JSON, default=list)
    simple_explanation: Mapped[str] = mapped_column(Text, default="")
    evidence: Mapped[str] = mapped_column(Text, default="")
    allergen_relevance: Mapped[list] = mapped_column(JSON, default=list)
    considerations: Mapped[list] = mapped_column(JSON, default=list)
    sources: Mapped[list] = mapped_column(JSON, default=list)


class ScanRecordModel(Base):
    __tablename__ = "scans"

    id: Mapped[str] = mapped_column(String(128), primary_key=True)
    user_id: Mapped[str] = mapped_column(
        String(128), ForeignKey("users.id", ondelete="CASCADE"), index=True
    )
    product_id: Mapped[str] = mapped_column(String(128), default="")
    product_name: Mapped[str] = mapped_column(String(255))
    manufacturer: Mapped[str] = mapped_column(String(255), default="")
    category: Mapped[str] = mapped_column(String(60), default="food")
    scan_method: Mapped[str] = mapped_column(String(60), default="ocr")
    ocr_confidence: Mapped[float] = mapped_column(Float, default=0.85)
    verdict_level: Mapped[str] = mapped_column(String(40), default="caution")
    raw_label_text: Mapped[str] = mapped_column(Text, default="")
    structured_payload: Mapped[dict] = mapped_column(JSON, default=dict)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow)


class AnalysisRecordModel(Base):
    __tablename__ = "analyses"

    id: Mapped[str] = mapped_column(String(128), primary_key=True)
    user_id: Mapped[str] = mapped_column(
        String(128), ForeignKey("users.id", ondelete="CASCADE"), index=True
    )
    product_id: Mapped[str] = mapped_column(String(128), default="")
    product_name: Mapped[str] = mapped_column(String(255))
    verdict: Mapped[str] = mapped_column(String(60))
    payload: Mapped[dict] = mapped_column(JSON, default=dict)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow)


class SavedProductModel(Base):
    __tablename__ = "saved_products"

    id: Mapped[str] = mapped_column(String(128), primary_key=True)
    user_id: Mapped[str] = mapped_column(
        String(128), ForeignKey("users.id", ondelete="CASCADE"), index=True
    )
    product_id: Mapped[str] = mapped_column(String(128), index=True)
    product_name: Mapped[str] = mapped_column(String(255))
    category: Mapped[str] = mapped_column(String(60), default="food")
    last_analyzed_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow)


class ComplaintModel(Base):
    __tablename__ = "complaints"

    id: Mapped[str] = mapped_column(String(128), primary_key=True)
    user_id: Mapped[str] = mapped_column(
        String(128), ForeignKey("users.id", ondelete="CASCADE"), index=True
    )
    category: Mapped[str] = mapped_column(String(120))
    product_name: Mapped[str] = mapped_column(String(255))
    manufacturer: Mapped[str] = mapped_column(String(255), default="")
    purchase_date: Mapped[str] = mapped_column(String(60), default="")
    description: Mapped[str] = mapped_column(Text)
    generated_draft: Mapped[str] = mapped_column(Text)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow)


class NotificationModel(Base):
    __tablename__ = "notifications"

    id: Mapped[str] = mapped_column(String(128), primary_key=True)
    user_id: Mapped[str] = mapped_column(
        String(128), ForeignKey("users.id", ondelete="CASCADE"), index=True
    )
    title: Mapped[str] = mapped_column(String(255))
    message: Mapped[str] = mapped_column(Text)
    notice_type: Mapped[str] = mapped_column(String(60), default="awareness")
    is_read: Mapped[bool] = mapped_column(Boolean, default=False)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=_utcnow)
