from app.pipeline.evidence_validator import validate_evidence
from app.pipeline.extraction import RawExtractedRequirement
from app.pipeline.preprocess import preprocess_input
from app.pipeline.semantic_validator import validate_semantics
from app.schemas.enums import RequirementStatus


def test_exact_evidence_confirms_requirement_with_offsets() -> None:
    text = "I need a website with product pages and Stripe checkout."
    raw = [
        RawExtractedRequirement(
            title="Product pages",
            description="Dedicated product catalog pages",
            status="confirmed",
            evidence_quote="product pages",
        )
    ]
    validated = validate_evidence(raw, text)
    assert len(validated) == 1
    req = validated[0]
    assert req.status == RequirementStatus.CONFIRMED
    assert req.match_type == "exact"
    assert req.evidence is not None
    assert text[req.evidence.start : req.evidence.end] == "product pages"


def test_unsupported_claim_becomes_missing_without_evidence() -> None:
    text = "I need a website for my clothing brand."
    raw = [
        RawExtractedRequirement(
            title="Multi-currency support",
            description="Supports USD and EUR",
            status="confirmed",
            evidence_quote="supports USD and EUR checkout",
        )
    ]
    validated = validate_evidence(raw, text)
    assert validated[0].status == RequirementStatus.MISSING
    assert validated[0].evidence is None
    assert validated[0].to_schema().status == RequirementStatus.MISSING


def test_semantic_validator_downgrades_confirmed_with_vague_terms() -> None:
    text = "I need a modern design for my site."
    preprocessed = preprocess_input(text)
    raw = [
        RawExtractedRequirement(
            title="Visual design",
            description="Modern visual direction",
            status="confirmed",
            evidence_quote="modern design",
        )
    ]
    ev_checked = validate_evidence(raw, text)
    sem_checked = validate_semantics(ev_checked, preprocessed)
    assert sem_checked[0].status == RequirementStatus.UNCLEAR
    assert "modern" in sem_checked[0].ambiguous_terms
