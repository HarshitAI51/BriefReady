from typing import Any

from fastapi.testclient import TestClient

from app.api.v1.analyze import get_orchestrator
from app.config import Settings
from app.main import create_app
from app.pipeline.orchestrator import PipelineOrchestrator
from app.providers.base import AIProvider
from app.providers.model_router import ModelRouter


class _FakeGeminiProvider(AIProvider):
    name = "gemini"
    model = "gemini-2.5-flash"

    def is_configured(self) -> bool:
        return True

    async def generate_structured_analysis(
        self, system_prompt: str, user_prompt: str
    ) -> dict[str, Any]:
        return {
            "requirements": [
                {
                    "title": "Product pages",
                    "description": "Display clothing products",
                    "status": "confirmed",
                    "evidence_quote": "product pages",
                    "ambiguous_terms": [],
                    "category_hint": "feature",
                },
                {
                    "title": "Visual design direction",
                    "description": "Modern aesthetic",
                    "status": "confirmed",
                    "evidence_quote": "modern",
                    "ambiguous_terms": ["modern"],
                    "category_hint": "design",
                },
            ],
            "unresolved_decisions": ["Payment gateway", "Launch deadline"],
            "candidate_questions": [
                {
                    "text": "Which payment gateways should be integrated?",
                    "category": "functionality",
                    "scope_impact": 9,
                    "dependency_impact": 9,
                    "timeline_impact": 7,
                    "risk_impact": 8,
                    "reason": "Payment integration drives checkout architecture.",
                    "related_requirement_titles": ["Product pages"],
                }
            ],
        }


def test_root_health_and_templates_endpoints() -> None:
    app = create_app()
    client = TestClient(app)

    root = client.get("/")
    assert root.status_code == 200
    assert root.json()["docs"] == "/docs"

    health = client.get("/api/v1/health")
    assert health.status_code == 200
    assert health.json() == {
        "success": True,
        "service": "BriefReady API",
        "status": "healthy",
    }

    templates = client.get("/api/v1/templates")
    assert templates.status_code == 200
    ids = {c["id"] for c in templates.json()["categories"]}
    assert {"website", "ui_ux", "mobile_app", "graphic_design", "video_editing", "generic"} <= ids


def test_analyze_endpoint_with_mocked_provider() -> None:
    app = create_app()
    fake_router = ModelRouter(primary=_FakeGeminiProvider())
    app.dependency_overrides[get_orchestrator] = lambda: PipelineOrchestrator(
        settings=Settings(),
        model_router=fake_router,
    )
    client = TestClient(app)

    response = client.post(
        "/api/v1/analyze",
        json={
            "text": "I need a modern e-commerce website for my clothing brand. It should have product pages and payment functionality. Finish it ASAP.",
            "project_type": None,
        },
    )
    assert response.status_code == 200
    data = response.json()
    assert data["project_type"] == "website"
    assert data["status"] == "completed"
    assert data["metadata"]["provider"] == "gemini"
    assert data["metadata"]["model"] == "gemini-2.5-flash"
    assert data["metadata"]["processing_time_ms"] >= 0
    assert data["requirements"][0]["status"] == "confirmed"
    assert data["requirements"][1]["status"] == "unclear"
    assert data["question_groups"][0]["questions"][0]["priority"] == "high"
    assert "Product pages" in data["brief"]["confirmed_scope"]
