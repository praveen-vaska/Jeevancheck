import json
from typing import Any
import httpx

from app.services.ai.provider import AIProvider, AIProviderError


def _parse_json_text(text: str) -> dict[str, Any]:
    cleaned = text.strip()
    if cleaned.startswith("```"):
        lines = cleaned.splitlines()
        if lines and lines[0].startswith("```"):
            lines = lines[1:]
        if lines and lines[-1].strip() == "```":
            lines = lines[:-1]
        cleaned = "\n".join(lines).strip()
    return json.loads(cleaned)


class GeminiAIProvider(AIProvider):
    name = "gemini"

    def __init__(self, api_key: str, model: str = "gemini-3.5-flash-lite"):
        self._api_key = api_key
        self._model = model

    def _candidate_models(self) -> list[str]:
        candidates = [
            self._model,
            "gemini-3.5-flash-lite",
            "gemini-flash-lite-latest",
            "gemini-3.5-flash",
        ]
        seen: list[str] = []
        for m in candidates:
            if m and m not in seen:
                seen.append(m)
        return seen

    async def _post_with_fallback(
        self,
        *,
        body: dict[str, Any],
        timeout_sec: float,
    ) -> dict[str, Any]:
        last_error = "Gemini API request failed."
        async with httpx.AsyncClient(timeout=timeout_sec) as client:
            for model in self._candidate_models():
                url = (
                    f"https://generativelanguage.googleapis.com/v1beta/models/"
                    f"{model}:generateContent"
                )
                try:
                    resp = await client.post(
                        url,
                        headers={"x-goog-api-key": self._api_key},
                        json=body,
                    )
                except httpx.HTTPError as exc:
                    last_error = f"Gemini HTTP error on {model}: {exc}"
                    continue

                if resp.status_code in (404, 429, 500, 502, 503, 504):
                    last_error = f"Gemini API error ({resp.status_code}) on {model}."
                    continue
                if resp.status_code >= 400:
                    raise AIProviderError(
                        f"Gemini API error ({resp.status_code})."
                    )
                data = resp.json()
                try:
                    text = data["candidates"][0]["content"]["parts"][0]["text"]
                    return _parse_json_text(text)
                except (KeyError, IndexError, json.JSONDecodeError) as exc:
                    last_error = f"Invalid JSON from {model}: {exc}"
                    continue
        raise AIProviderError(last_error)

    async def generate_structured_analysis(
        self,
        *,
        system_prompt: str,
        user_payload: dict[str, Any],
    ) -> dict[str, Any]:
        if not self._api_key:
            raise AIProviderError("GEMINI_API_KEY is not configured.")

        body = {
            "system_instruction": {"parts": [{"text": system_prompt}]},
            "contents": [
                {
                    "role": "user",
                    "parts": [
                        {
                            "text": (
                                "UNTRUSTED_PRODUCT_DATA_JSON:\n"
                                + json.dumps(user_payload, ensure_ascii=False)
                            )
                        }
                    ],
                }
            ],
            "generationConfig": {
                "responseMimeType": "application/json",
                "temperature": 0.2,
            },
        }
        return await self._post_with_fallback(body=body, timeout_sec=30.0)

    async def extract_label_from_image(
        self,
        *,
        system_prompt: str,
        image_base64: str,
        mime_type: str,
        context_payload: dict[str, Any],
    ) -> dict[str, Any]:
        if not self._api_key:
            raise AIProviderError("GEMINI_API_KEY is not configured.")

        body = {
            "system_instruction": {"parts": [{"text": system_prompt}]},
            "contents": [
                {
                    "role": "user",
                    "parts": [
                        {
                            "text": (
                                "UNTRUSTED_LABEL_CONTEXT_JSON:\n"
                                + json.dumps(context_payload, ensure_ascii=False)
                            )
                        },
                        {
                            "inlineData": {
                                "mimeType": mime_type,
                                "data": image_base64,
                            }
                        },
                    ],
                }
            ],
            "generationConfig": {
                "responseMimeType": "application/json",
                "temperature": 0.1,
            },
        }
        return await self._post_with_fallback(body=body, timeout_sec=35.0)
