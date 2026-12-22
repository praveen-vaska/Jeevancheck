from datetime import datetime
from typing import Any
from pydantic import BaseModel, Field


class AuthVerifyRequest(BaseModel):
    id_token: str = Field(..., min_length=1, max_length=4096)


class AuthVerifyResponse(BaseModel):
    uid: str
    email: str = ""
    name: str = ""
    verified: bool = True


class UserProfileResponse(BaseModel):
    id: str
    email: str
    name: str
    phone: str = ""
    country: str = "India"
    preferred_language: str = "English"


class UserProfileUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=120)
    phone: str | None = Field(default=None, max_length=40)
    country: str | None = Field(default=None, max_length=80)
    preferred_language: str | None = Field(default=None, max_length=40)


class HealthProfilePayload(BaseModel):
    age_group: str = "adult"
    gender: str = ""
    country: str = "India"
    preferred_language: str = "English"
    dietary_preference: str = "vegetarian"
    has_diabetes: bool = False
    has_high_blood_pressure: bool = False
    has_heart_concerns: bool = False
    has_high_cholesterol: bool = False
    is_pregnant_or_nursing: bool = False
    has_sensitive_skin: bool = False
    allergies: list[str] = Field(default_factory=list, max_length=50)
    other_conditions: list[str] = Field(default_factory=list, max_length=30)
    privacy_consent_accepted: bool = True


class AnalysisInput(BaseModel):
    product_id: str | None = None
    product_name: str = Field(..., min_length=1, max_length=255)
    manufacturer: str = Field(default="", max_length=255)
    category: str = Field(default="food", max_length=60)
    ingredients: list[str] = Field(default_factory=list, max_length=120)
    nutrition: dict[str, Any] = Field(default_factory=dict)
    allergens: list[str] = Field(default_factory=list, max_length=40)
    label_text: str = Field(default="", max_length=6000)
    question: str | None = Field(default=None, max_length=500)
    health_preferences: dict[str, Any] = Field(default_factory=dict)


class IngredientExplanation(BaseModel):
    name: str
    purpose: str
    explanation: str
    considerations: list[str] = Field(default_factory=list)
    confidence: str = "medium"


class AIAnalysisOutput(BaseModel):
    id: str
    product_name: str
    category: str
    verdict: str  # SAFE FOR YOUR PREFERENCES | CAUTION | NOT RECOMMENDED FOR YOUR PROFILE | INCOMPLETE
    product_summary: str
    data_completeness_pct: int = Field(ge=0, le=100)
    ingredient_explanations: list[IngredientExplanation] = Field(default_factory=list)
    nutrition_interpretation: str
    allergen_observations: list[str] = Field(default_factory=list)
    profile_observations: list[str] = Field(default_factory=list)
    potential_concerns: list[str] = Field(default_factory=list)
    suggested_actions: list[str] = Field(default_factory=list)
    questions_for_professional: list[str] = Field(default_factory=list)
    evidence_references: list[str] = Field(default_factory=list)
    missing_data: list[str] = Field(default_factory=list)
    confidence_note: str
    disclaimer: str
    ai_provider_used: str = "deterministic-rules"


class ScanImageExtractRequest(BaseModel):
    image_base64: str = Field(..., min_length=32, max_length=12_000_000)
    mime_type: str = Field(default="image/jpeg", max_length=40)
    category_hint: str = Field(default="food", max_length=60)
    mlkit_raw_text: str = Field(default="", max_length=10000)
    preferred_language: str = Field(default="English", max_length=40)


class ScanImageExtractResponse(BaseModel):
    product_name: str = ""
    manufacturer: str = ""
    category: str = "food"
    ingredients: list[str] = Field(default_factory=list)
    allergens: list[str] = Field(default_factory=list)
    nutrition: dict[str, Any] = Field(default_factory=dict)
    expiry_date: str | None = None
    manufacturing_date: str | None = None
    batch_number: str | None = None
    active_ingredients: list[str] = Field(default_factory=list)
    strength: str = ""
    dosage_instructions: str = ""
    cosmetic_warnings: str = ""
    usage_instructions: str = ""
    raw_label_text: str = ""
    confidence: float = Field(default=0.85, ge=0.0, le=1.0)
    quality_warnings: list[str] = Field(default_factory=list)
    ai_provider_used: str = "gemini-vision"


class ScanCreateRequest(BaseModel):
    product_id: str = ""
    product_name: str = Field(..., min_length=1, max_length=255)
    manufacturer: str = Field(default="", max_length=255)
    category: str = Field(default="food", max_length=60)
    scan_method: str = Field(default="ocr", max_length=60)
    ocr_confidence: float = Field(default=0.85, ge=0.0, le=1.0)
    verdict_level: str = Field(default="caution", max_length=40)
    raw_label_text: str = Field(default="", max_length=8000)
    structured_payload: dict[str, Any] = Field(default_factory=dict)


class SavedProductRequest(BaseModel):
    product_id: str = Field(..., min_length=1, max_length=128)
    product_name: str = Field(..., min_length=1, max_length=255)
    category: str = Field(default="food", max_length=60)


class ComplaintCreateRequest(BaseModel):
    category: str = Field(..., min_length=2, max_length=120)
    product_name: str = Field(..., min_length=1, max_length=255)
    manufacturer: str = Field(default="", max_length=255)
    purchase_date: str = Field(default="", max_length=60)
    description: str = Field(..., min_length=10, max_length=4000)


class NotificationOut(BaseModel):
    id: str
    title: str
    message: str
    notice_type: str
    is_read: bool
    created_at: datetime
