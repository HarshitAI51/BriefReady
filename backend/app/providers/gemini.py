import asyncio
import json
from typing import Any

from google import genai
from google.genai import types

from app.config import get_settings
from app.providers.base import AIProvider
from app.schemas.ai_extraction import AIExtractionResponse
from app.utils.exceptions import ProviderError


class GeminiProviderError(ProviderError):
    """Raised when Gemini analysis fails."""


def parse_json_payload(raw_text: str) -> dict[str, Any]:
    cleaned = raw_text.strip()
    if cleaned.startswith("```"):
        lines = cleaned.splitlines()
        if lines and lines[0].startswith("```"):
            lines = lines[1:]
        if lines and lines[-1].strip() == "```":
            lines = lines[:-1]
        cleaned = "\n".join(lines).strip()
    try:
        parsed = json.loads(cleaned)
    except json.JSONDecodeError as exc:
        raise GeminiProviderError(f"Provider returned invalid JSON: {exc}") from exc
    if not isinstance(parsed, dict):
        raise GeminiProviderError("Provider JSON root must be an object.")
    return parsed


class GeminiProvider(AIProvider):
    name = "gemini"

    def __init__(
        self,
        api_key: str | None = None,
        model: str | None = None,
        timeout_seconds: int | None = None,
    ) -> None:
        settings = get_settings()
        self.api_key = (api_key if api_key is not None else settings.gemini_api_key).strip()
        self.model = model or settings.gemini_model
        self.timeout_seconds = (
            timeout_seconds if timeout_seconds is not None else settings.provider_timeout_seconds
        )
        self._client = genai.Client(api_key=self.api_key) if self.api_key else None

    def is_configured(self) -> bool:
        return bool(self.api_key)

    async def generate_analysis(self, prompt: str) -> AIExtractionResponse:
        if not self.is_configured() or self._client is None:
            raise GeminiProviderError("Gemini API key is not configured.")

        try:
            response = await asyncio.wait_for(
                self._client.aio.models.generate_content(
                    model=self.model,
                    contents=prompt,
                    config=types.GenerateContentConfig(
                        temperature=0.1,
                        response_mime_type="application/json",
                        response_schema=AIExtractionResponse,
                    ),
                ),
                timeout=self.timeout_seconds,
            )
        except TimeoutError as exc:
            raise GeminiProviderError("Gemini request timed out.") from exc
        except Exception as exc:
            raise GeminiProviderError(f"Gemini request failed: {type(exc).__name__}") from exc

        if not getattr(response, "text", None):
            raise GeminiProviderError("Gemini returned an empty response.")

        try:
            return AIExtractionResponse.model_validate_json(response.text)
        except Exception as exc:
            raise GeminiProviderError(f"Gemini output failed schema validation: {exc}") from exc

    async def generate_structured_analysis(
        self,
        system_prompt: str,
        user_prompt: str,
    ) -> dict[str, Any]:
        if not self.is_configured() or self._client is None:
            raise GeminiProviderError("Gemini API key is not configured.")

        try:
            response = await asyncio.wait_for(
                self._client.aio.models.generate_content(
                    model=self.model,
                    contents=user_prompt,
                    config=types.GenerateContentConfig(
                        system_instruction=system_prompt,
                        temperature=0.1,
                        response_mime_type="application/json",
                    ),
                ),
                timeout=self.timeout_seconds,
            )
        except TimeoutError as exc:
            raise GeminiProviderError("Gemini request timed out.") from exc
        except Exception as exc:
            raise GeminiProviderError(f"Gemini request failed: {type(exc).__name__}") from exc

        if not getattr(response, "text", None):
            raise GeminiProviderError("Gemini returned an empty response.")

        return parse_json_payload(response.text)
