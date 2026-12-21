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
