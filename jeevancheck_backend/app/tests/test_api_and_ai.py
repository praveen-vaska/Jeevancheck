import pytest

from app.core.config import Settings
from app.schemas.contracts import AnalysisInput, ScanImageExtractRequest
from app.services.ai.analyzer import run_image_label_extraction, run_product_analysis
from app.services.ai.provider import AIProvider


class _StubAIProvider(AIProvider):
    name = "stub-ai"

    async def extract_label_from_image(
        self, *, system_prompt, image_base64, mime_type, context_payload
    ):
        assert len(image_base64) >= 32
        return {
            "product_name": "Peanut Chikki",
            "manufacturer": "Desi Craft",
            "category": "food",
            "ingredients": ["Roasted Peanuts", "Jaggery", "Sugar"],
            "allergens": ["Peanuts"],
            "nutrition": {
                "serving_size": "30g",
                "energy_kcal": 152,
                "carbs_g": 16.5,
                "sugar_g": 11.2,
                "protein_g": 4.8,
            },
            "expiry_date": "2027-08-01",
            "batch_number": "PC-99",
            "raw_label_text": "Peanut Chikki Ingredients Roasted Peanuts Jaggery",
            "confidence": 0.95,
            "quality_warnings": [],
        }

    async def generate_structured_analysis(self, *, system_prompt, user_payload):
        assert "UNTRUSTED_PRODUCT_DATA_JSON" not in str(user_payload)
        assert "email" not in user_payload.get("health_preferences", {})
        return {
            "product_summary": "Peanut Chikki contains peanuts and added sugar.",
            "nutrition_interpretation": "High energy density with 35g sugar.",
            "ingredient_explanations": [
                {
                    "name": "Peanuts",
                    "purpose": "Primary nut base",
                    "explanation": "Rich in protein and fats; major allergen.",
                    "considerations": ["Avoid if peanut-allergic"],
                    "confidence": "high",
                }
            ],
            "suggested_actions": ["Check serving portion"],
            "questions_for_professional": ["What serving fits my diabetes plan?"],
            "evidence_references": ["Label text"],
            "confidence_note": "Extracted from label",
        }


def test_health_and_user_profile_crud(client):
    assert client.get("/health").status_code == 200
    me = client.get("/api/v1/users/me")
    assert me.status_code == 200
    assert me.json()["email"] == "praveen@example.com"

    hp = client.put(
        "/api/v1/health-profile",
        json={
            "has_diabetes": True,
            "allergies": ["Peanuts"],
            "dietary_preference": "vegetarian",
        },
    )
    assert hp.status_code == 200
    assert hp.json()["has_diabetes"] is True


def test_scans_saved_and_complaints_flow(client):
    scan_resp = client.post(
        "/api/v1/scans",
        json={
            "product_name": "Peanut Chikki",
            "category": "food",
            "ocr_confidence": 0.91,
        },
    )
    assert scan_resp.status_code == 201
    scan_id = scan_resp.json()["id"]

    assert len(client.get("/api/v1/scans").json()) == 1
    assert client.delete(f"/api/v1/scans/{scan_id}").status_code == 200

    saved_resp = client.post(
        "/api/v1/saved-products",
        json={
            "product_id": "prod_choc_01",
            "product_name": "Chocolate Bar",
            "category": "food",
        },
    )
    assert saved_resp.status_code == 201

    complaint = client.post(
        "/api/v1/complaints",
        json={
            "category": "Misleading Front-of-Pack Claim",
            "product_name": "Fruit Nectar",
            "description": "Pack claims pure juice despite 30g added sugar.",
        },
    )
    assert complaint.status_code == 201
    assert "REQUIRES USER VERIFICATION" in complaint.json()["generated_draft"]


@pytest.mark.asyncio
async def test_ai_analysis_deterministic_and_provider_stub():
    payload = AnalysisInput(
        product_name="Peanut Chikki",
        category="food",
        ingredients=["Peanuts", "Sugar", "Jaggery"],
        nutrition={"energy_kcal": 450, "sugar_g": 35},
        allergens=["Peanuts"],
        health_preferences={
            "has_diabetes": True,
            "allergies": ["Peanuts"],
            "email": "should_be_stripped@example.com",
        },
    )
    result = await run_product_analysis(
        payload=payload,
        settings=Settings(),
        provider_override=_StubAIProvider(),
    )
    assert result.verdict == "NOT RECOMMENDED FOR YOUR PROFILE"
    assert "Peanuts" in result.allergen_observations
    assert result.ai_provider_used == "stub-ai"


@pytest.mark.asyncio
async def test_ai_vision_image_label_extraction_stub():
    req = ScanImageExtractRequest(
        image_base64="A" * 64,
        mime_type="image/jpeg",
        category_hint="food",
        preferred_language="Telugu",
    )
    out = await run_image_label_extraction(
        payload=req,
        settings=Settings(),
        provider_override=_StubAIProvider(),
    )
    assert out.product_name == "Peanut Chikki"
    assert "Roasted Peanuts" in out.ingredients
    assert out.nutrition["carbs_g"] == 16.5
    assert out.ai_provider_used == "stub-ai-vision"
