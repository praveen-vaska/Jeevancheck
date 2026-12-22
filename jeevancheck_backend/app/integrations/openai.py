import json
from typing import Any
import httpx

from app.services.ai.provider import AIProvider, AIProviderError


class OpenAIAIProvider(AIProvider):
    name = "openai"

    def __init__(self, api_key: str, model: str = "gpt-4o-mini"):
        self._api_key = api_key
        self._model = model

    async def generate_structured_analysis(
        self,
        *,
        system_prompt: str,
        user_payload: dict[str, Any],
    ) -> dict[str, Any]:
        if not self._api_key:
            raise AIProviderError("OPENAI_API_KEY is not configured.")

        body = {
            "model": self._model,
            "temperature": 0.2,
            "response_format": {"type": "json_object"},
            "messages": [
                {"role": "system", "content": system_prompt},
                {
                    "role": "user",
                    "content": (
                        "UNTRUSTED_PRODUCT_DATA_JSON:\n"
                        + json.dumps(user_payload, ensure_ascii=False)
                    ),
                },
            ],
        }
        async with httpx.AsyncClient(timeout=30.0) as client:
            resp = await client.post(
                "https://api.openai.com/v1/chat/completions",
                headers={"Authorization": f"Bearer {self._api_key}"},
                json=body,
            )
        if resp.status_code >= 400:
            raise AIProviderError(
                f"OpenAI API error ({resp.status_code})."
            )
        data = resp.json()
        try:
            content = data["choices"][0]["message"]["content"]
            return json.loads(content)
        except (KeyError, IndexError, json.JSONDecodeError) as exc:
            raise AIProviderError("Invalid structured JSON returned by OpenAI.") from exc

    async def extract_label_from_image(
        self,
        *,
        system_prompt: str,
        image_base64: str,
        mime_type: str,
        context_payload: dict[str, Any],
    ) -> dict[str, Any]:
        if not self._api_key:
            raise AIProviderError("OPENAI_API_KEY is not configured.")

        body = {
            "model": self._model,
            "temperature": 0.1,
            "response_format": {"type": "json_object"},
            "messages": [
                {"role": "system", "content": system_prompt},
                {
                    "role": "user",
                    "content": [
                        {
                            "type": "text",
                            "text": (
                                "UNTRUSTED_LABEL_CONTEXT_JSON:\n"
                                + json.dumps(context_payload, ensure_ascii=False)
                            ),
                        },
                        {
                            "type": "image_url",
                            "image_url": {
                                "url": f"data:{mime_type};base64,{image_base64}",
                            },
                        },
                    ],
                },
            ],
        }
        async with httpx.AsyncClient(timeout=35.0) as client:
            resp = await client.post(
                "https://api.openai.com/v1/chat/completions",
                headers={"Authorization": f"Bearer {self._api_key}"},
                json=body,
            )
        if resp.status_code >= 400:
            raise AIProviderError(
                f"OpenAI Vision API error ({resp.status_code})."
            )
        data = resp.json()
        try:
            content = data["choices"][0]["message"]["content"]
            return json.loads(content)
        except (KeyError, IndexError, json.JSONDecodeError) as exc:
            raise AIProviderError("Invalid structured JSON returned by OpenAI Vision.") from exc
