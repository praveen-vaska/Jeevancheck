from abc import ABC, abstractmethod
from typing import Any


class AIProviderError(Exception):
    pass


class AIProvider(ABC):
    name: str

    @abstractmethod
    async def generate_structured_analysis(
        self,
        *,
        system_prompt: str,
        user_payload: dict[str, Any],
    ) -> dict[str, Any]:
        """Generate structured JSON analysis output validated downstream by Pydantic."""

    @abstractmethod
    async def extract_label_from_image(
        self,
        *,
        system_prompt: str,
        image_base64: str,
        mime_type: str,
        context_payload: dict[str, Any],
    ) -> dict[str, Any]:
        """Extract structured package label fields from a captured photo."""
