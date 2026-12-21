from typing import Any

ALLERGEN_ALIASES: dict[str, list[str]] = {
    "peanuts": ["peanut", "peanuts", "groundnut", "arachis"],
    "tree nuts": ["almond", "cashew", "walnut", "pistachio", "hazelnut"],
    "milk": ["milk", "dairy", "whey", "casein", "lactose", "butter"],
    "soy": ["soy", "soya", "soybean", "lecithin"],
    "gluten": ["gluten", "wheat", "barley", "rye", "maida", "malt"],
    "eggs": ["egg", "eggs", "albumin", "egg white", "egg yolk"],
    "seafood": ["fish", "shrimp", "prawn", "crab", "shellfish", "tuna"],
    "sesame": ["sesame", "til", "tahini"],
}


def evaluate_deterministic_rules(
    *,
    product_name: str,
    category: str,
    ingredients: list[str],
    nutrition: dict[str, Any],
    allergens: list[str],
    preferences: dict[str, Any],
) -> dict[str, Any]:
    searchable = " ".join([*ingredients, *allergens]).lower()

    matched_allergens: list[str] = []
    for raw_allergy in preferences.get("allergies", []):
        key = str(raw_allergy).strip().lower()
        if not key:
            continue
        aliases = ALLERGEN_ALIASES.get(key, [key])
        if any(alias in searchable for alias in aliases):
            matched_allergens.append(str(raw_allergy))

    profile_observations: list[str] = []
    potential_concerns: list[str] = []
    missing_data: list[str] = []

    if not ingredients:
        missing_data.append("Ingredients list")
    if category in ("food", "beverages") and not nutrition:
        missing_data.append("Nutrition panel values")

    sugar = _to_float(nutrition.get("sugar_g") or nutrition.get("sugar_per_100g"))
    sodium = _to_float(nutrition.get("sodium_mg"))
    sat_fat = _to_float(nutrition.get("saturated_fat_g"))

    if sugar is not None and sugar > 25:
        potential_concerns.append(
            f"Contains {sugar:.1f}g sugar (elevated added sweetness level)."
        )
    if preferences.get("has_diabetes") and sugar is not None and sugar > 10:
        profile_observations.append(
            f"Contains {sugar:.1f}g sugar, which merits caution for diabetes management."
        )

    if sodium is not None and sodium > 500:
        potential_concerns.append(f"Contains {sodium:.0f}mg sodium.")
        if preferences.get("has_high_blood_pressure"):
            profile_observations.append(
                f"Sodium is {sodium:.0f}mg, relevant for blood pressure monitoring."
            )

    if (
        (preferences.get("has_heart_concerns") or preferences.get("has_high_cholesterol"))
        and sat_fat is not None
        and sat_fat > 5
    ):
        profile_observations.append(
            f"Saturated fat is {sat_fat:.1f}g; review serving size for heart/cholesterol goals."
        )

    if category == "medicines":
        profile_observations.append(
            "Medicine package labels are informational only; confirm dosing and interactions with a pharmacist or doctor."
        )
    elif category in ("cosmetics", "personalcare") and preferences.get(
        "has_sensitive_skin"
    ):
        if any(tok in searchable for tok in ("fragrance", "parfum", "salicylic", "sulfate")):
            profile_observations.append(
                "Contains potential skin sensitizers (e.g. fragrance or active acids); patch testing is advisable."
            )

    completeness = 100
    if not ingredients:
        completeness -= 40
    if category in ("food", "beverages") and not nutrition:
        completeness -= 35

    if matched_allergens:
        verdict = "NOT RECOMMENDED FOR YOUR PROFILE"
    elif missing_data:
        verdict = "INCOMPLETE LABEL DATA"
    elif profile_observations or potential_concerns or category == "medicines":
        verdict = "CAUTION"
    else:
        verdict = "SAFE FOR YOUR PREFERENCES"

    return {
        "verdict": verdict,
        "matched_allergens": matched_allergens,
        "profile_observations": profile_observations,
        "potential_concerns": potential_concerns,
        "missing_data": missing_data,
        "data_completeness_pct": max(20, completeness),
    }


def _to_float(val: Any) -> float | None:
    if val is None:
        return None
    try:
        return float(val)
    except (TypeError, ValueError):
        return None
