from abc import ABC, abstractmethod
from typing import Any


class AIProvider(ABC):
    """Abstract interface for structured LLM extraction providers."""

    name: str

    @abstractmethod
    def is_configured(self) -> bool:
        """Return True if the provider has credentials configured."""

    @abstractmethod
    async def generate_structured_analysis(
        self,
        system_prompt: str,
        user_prompt: str,
    ) -> dict[str, Any]:
        """Call the provider and return parsed JSON dictionary."""
