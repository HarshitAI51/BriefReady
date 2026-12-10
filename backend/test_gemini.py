import asyncio
import json
from pathlib import Path

from app.pipeline.extraction import ExtractionService
from app.providers.gemini import GeminiProvider, GeminiProviderError


async def main() -> None:
    checklist_path = (
        Path(__file__).parent / "app" / "data" / "checklists" / "website.json"
    )
    with checklist_path.open("r", encoding="utf-8") as file:
        checklist = json.load(file)

    provider = GeminiProvider()
    if not provider.is_configured():
        print(
            "GEMINI_API_KEY is not set in backend/.env. "
            "Add your key to backend/.env and re-run `python -m test_gemini`."
        )
        return

    service = ExtractionService(provider)
    sample_request = (
        "I need a modern e-commerce website for my clothing brand. "
        "It should have product pages and payment functionality. Finish it ASAP."
    )

    try:
        result = await service.extract(
            original_text=sample_request,
            project_type="website",
            checklist=checklist,
        )
        print(result.model_dump_json(indent=2))
    except GeminiProviderError as exc:
        print(f"Gemini extraction failed: {exc.message}")


if __name__ == "__main__":
    asyncio.run(main())
