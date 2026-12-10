from dataclasses import dataclass, field

from app.pipeline.extraction import RawExtractedRequirement
from app.schemas.enums import RequirementStatus
from app.schemas.requirement import Evidence, Requirement
from app.utils.matching import find_evidence_match


@dataclass
class ValidatedRequirement:
    id: str
    title: str
    description: str | None
    status: RequirementStatus
    evidence: Evidence | None
    match_type: str = "none"
    confidence: float = 0.0
    ambiguous_terms: list[str] = field(default_factory=list)
    category_hint: str = "general"

    def to_schema(self) -> Requirement:
        return Requirement(
            id=self.id,
            title=self.title,
            description=self.description,
            status=self.status,
            evidence=self.evidence,
        )


def _parse_status(raw_status: str) -> RequirementStatus:
    mapping = {
        "confirmed": RequirementStatus.CONFIRMED,
        "unclear": RequirementStatus.UNCLEAR,
        "missing": RequirementStatus.MISSING,
    }
    return mapping.get(raw_status.lower().strip(), RequirementStatus.UNCLEAR)


def validate_evidence(
    raw_requirements: list[RawExtractedRequirement],
    original_text: str,
    fuzzy_threshold: int = 85,
) -> list[ValidatedRequirement]:
    """Verify every requirement's quote against original_text and compute character offsets.

    Fuzzy matches cannot confirm a requirement, and unmatched requirements become MISSING.
    """
    validated: list[ValidatedRequirement] = []

    for idx, raw in enumerate(raw_requirements, start=1):
        status = _parse_status(raw.status)
        match = find_evidence_match(
            original_text=original_text,
            quote=raw.evidence_quote,
            fuzzy_threshold=fuzzy_threshold,
        )

        if match.matched and match.end > 0:
            evidence = Evidence(
                quote=match.quote,
                start=match.start,
                end=match.end,
            )
            if match.match_type == "fuzzy" and status == RequirementStatus.CONFIRMED:
                status = RequirementStatus.UNCLEAR
        else:
            evidence = None
            status = RequirementStatus.MISSING

        validated.append(
            ValidatedRequirement(
                id=f"req_{idx:03d}",
                title=raw.title,
                description=raw.description or None,
                status=status,
                evidence=evidence,
                match_type=match.match_type,
                confidence=match.confidence,
                ambiguous_terms=list(raw.ambiguous_terms),
                category_hint=raw.category_hint,
            )
        )

    return validated
