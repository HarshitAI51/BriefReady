from dataclasses import dataclass
from typing import Any

from app.logging.logger import get_logger
from app.providers.base import AIProvider
from app.utils.exceptions import ProviderError

logger = get_logger(__name__)


@dataclass(frozen=True)
class RouterResult:
    payload: dict[str, Any]
    provider_name: str
    model_name: str
    degraded: bool


class ModelRouter:
    """Routes structured extraction to primary provider (Gemini) with fallback (Groq)."""

    def __init__(self, primary: AIProvider, fallback: AIProvider | None = None) -> None:
        self.primary = primary
        self.fallback = fallback

    async def generate_structured_analysis(
        self,
        system_prompt: str,
        user_prompt: str,
    ) -> RouterResult:
        errors: list[str] = []

        if self.primary.is_configured():
            try:
                payload = await self.primary.generate_structured_analysis(system_prompt, user_prompt)
                return RouterResult(
                    payload=payload,
                    provider_name=self.primary.name,
                    model_name=getattr(self.primary, "model", "unknown"),
                    degraded=False,
                )
            except ProviderError as exc:
                logger.warning("Primary provider %s failed: %s", self.primary.name, exc.message)
                errors.append(f"{self.primary.name}: {exc.message}")
        else:
            errors.append(f"{self.primary.name}: not configured")

        if self.fallback is not None and self.fallback.is_configured():
            try:
                payload = await self.fallback.generate_structured_analysis(system_prompt, user_prompt)
                return RouterResult(
                    payload=payload,
                    provider_name=self.fallback.name,
                    model_name=getattr(self.fallback, "model", "unknown"),
                    degraded=True,
                )
            except ProviderError as exc:
                logger.warning("Fallback provider %s failed: %s", self.fallback.name, exc.message)
                errors.append(f"{self.fallback.name}: {exc.message}")
        elif self.fallback is not None:
            errors.append(f"{self.fallback.name}: not configured")

        raise ProviderError("All AI providers failed or are unconfigured: " + "; ".join(errors))
