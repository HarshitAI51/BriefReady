from app.pipeline.brief_builder import TO_BE_CONFIRMED, build_brief
from app.pipeline.evidence_validator import ValidatedRequirement
from app.pipeline.preprocess import preprocess_input
from app.schemas.enums import ProjectType, RequirementStatus
from app.schemas.requirement import Evidence


def test_brief_builder_is_deterministic_and_marks_unresolved_fields() -> None:
    text = "I need a website with product pages. Finish it ASAP."
    preprocessed = preprocess_input(text)
    reqs = [
        ValidatedRequirement(
            id="req_001",
            title="Product pages",
            description=None,
            status=RequirementStatus.CONFIRMED,
            evidence=Evidence(quote="product pages", start=22, end=35),
        ),
        ValidatedRequirement(
            id="req_002",
            title="Payment methods",
            description=None,
            status=RequirementStatus.MISSING,
            evidence=None,
        ),
    ]

    brief = build_brief(
        project_type=ProjectType.WEBSITE,
        preprocessed=preprocessed,
        requirements=reqs,
        unresolved_decisions=["Launch deadline"],
    )

    assert "Product pages" in brief.confirmed_scope
    assert brief.timeline == TO_BE_CONFIRMED
    assert "Launch deadline" in brief.unresolved_items
    assert "Payment methods" in brief.unresolved_items
