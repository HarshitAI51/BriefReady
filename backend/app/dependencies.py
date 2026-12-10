from fastapi import Depends

from app.config import Settings, get_settings
from app.providers.gemini import GeminiProvider
from app.providers.groq import GroqProvider
from app.providers.model_router import ModelRouter


def get_model_router(settings: Settings = Depends(get_settings)) -> ModelRouter:
    cfg = settings
    return ModelRouter(
        primary=GeminiProvider(
            api_key=cfg.gemini_api_key,
            model=cfg.gemini_model,
            timeout_seconds=cfg.provider_timeout_seconds,
        ),
        fallback=GroqProvider(
            api_key=cfg.groq_api_key,
            model=cfg.groq_model,
            timeout_seconds=cfg.provider_timeout_seconds,
        ),
    )
