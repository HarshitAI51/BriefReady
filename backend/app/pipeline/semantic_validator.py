from dataclasses import replace

from app.pipeline.evidence_validator import ValidatedRequirement
from app.pipeline.preprocess import PreprocessedInput
from app.schemas.enums import RequirementStatus


def validate_semantics(
    requirements: list[ValidatedRequirement],
    preprocessed: PreprocessedInput,
) -> list[ValidatedRequirement]:
    """Ensure confirmed requirements have exact evidence and no unresolved ambiguity."""
    vague_set = {t.lower() for t in preprocessed.vague_phrases}
    updated: list[ValidatedRequirement] = []

    for req in requirements:
        ambiguous = list(req.ambiguous_terms)
        if req.evidence and req.evidence.quote:
            quote_lower = req.evidence.quote.lower()
            for term in vague_set:
                if term in quote_lower and term not in {a.lower() for a in ambiguous}:
                    ambiguous.append(term)

        status = req.status
        if status == RequirementStatus.CONFIRMED:
            has_exact_evidence = (
                req.evidence is not None
                and req.match_type == "exact"
                and req.evidence.start >= 0
            )
            if not has_exact_evidence or ambiguous:
                status = RequirementStatus.UNCLEAR

        updated.append(
            replace(
                req,
                status=status,
                ambiguous_terms=ambiguous,
            )
        )

    return updated
