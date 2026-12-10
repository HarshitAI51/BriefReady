import pytest
from pydantic import ValidationError

from app.pipeline.extraction import ExtractionService
from app.schemas.ai_extraction import AIExtractionResponse, AIQuestion, AIRequirement
from app.schemas.enums import ProjectType, QuestionCategory, RequirementStatus


def test_ai_requirement_enforces_evidence_rules() -> None:
    # Confirmed without evidence_quote should fail
    with pytest.raises(ValidationError):
        AIRequirement(
            title="Product pages",
            description="Catalog pages",
            status=RequirementStatus.CONFIRMED,
            evidence_quote=None,
        )

    # Missing with evidence_quote should fail
    with pytest.raises(ValidationError):
        AIRequirement(
            title="Launch date",
            description="No date given",
            status=RequirementStatus.MISSING,
            evidence_quote="ASAP",
        )

    # Valid confirmed and missing requirements
    confirmed = AIRequirement(
        title="Product pages",
        description="Catalog pages",
        status=RequirementStatus.CONFIRMED,
        evidence_quote="product pages",
    )
    missing = AIRequirement(
        title="Launch date",
        description="No date given",
        status=RequirementStatus.MISSING,
        evidence_quote=None,
    )
    assert confirmed.evidence_quote == "product pages"
    assert missing.evidence_quote is None


@pytest.mark.asyncio
async def test_extraction_service_returns_ai_extraction_response() -> None:
    class _FakeProvider:
        async def generate_analysis(self, prompt: str) -> AIExtractionResponse:
            assert "<client_message>" in prompt
            return AIExtractionResponse(
                project_type=ProjectType.WEBSITE,
                requirements=[
                    AIRequirement(
                        title="Product pages",
                        description="Display products",
                        status=RequirementStatus.CONFIRMED,
                        evidence_quote="product pages",
                    )
                ],
                clarification_questions=[
                    AIQuestion(
                        text="Which payment gateways should be supported?",
                        category=QuestionCategory.FUNCTIONALITY,
                        related_requirement_titles=["Product pages"],
                    )
                ],
                vague_terms=["modern", "ASAP"],
                analysis_notes=["Timeline is ambiguous."],
            )

    service = ExtractionService(provider=_FakeProvider())  # type: ignore[arg-type]
    result = await service.extract(
        original_text="I need a modern website with product pages. Finish ASAP.",
        project_type="website",
        checklist=[{"id": "website_001", "decision": "Required functionality"}],
    )
    assert result.project_type == ProjectType.WEBSITE
    assert len(result.requirements) == 1
    assert result.vague_terms == ["modern", "ASAP"]
