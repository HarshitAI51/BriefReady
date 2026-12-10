from dataclasses import replace

from rapidfuzz import fuzz

from app.pipeline.evidence_validator import ValidatedRequirement
from app.schemas.enums import RequirementStatus

_STATUS_RANK = {
    RequirementStatus.CONFIRMED: 3,
    RequirementStatus.UNCLEAR: 2,
    RequirementStatus.MISSING: 1,
}


def merge_requirements(
    requirements: list[ValidatedRequirement],
    similarity_threshold: int = 88,
) -> list[ValidatedRequirement]:
    """Merge duplicate or near-duplicate requirements while keeping strongest evidence."""
    merged: list[ValidatedRequirement] = []

    for req in requirements:
        norm_title = req.title.strip().lower()
        duplicate_idx: int | None = None

        for i, existing in enumerate(merged):
            if fuzz.token_sort_ratio(norm_title, existing.title.strip().lower()) >= similarity_threshold:
                duplicate_idx = i
                break

        if duplicate_idx is None:
            merged.append(req)
            continue

        existing = merged[duplicate_idx]
        if _STATUS_RANK[req.status] > _STATUS_RANK[existing.status]:
            preferred_status = req.status
            preferred_evidence = req.evidence
            preferred_match_type = req.match_type
            preferred_confidence = req.confidence
        else:
            preferred_status = existing.status
            preferred_evidence = existing.evidence
            preferred_match_type = existing.match_type
            preferred_confidence = existing.confidence

        if preferred_evidence is None and req.evidence is not None:
            preferred_evidence = req.evidence
            preferred_match_type = req.match_type
            preferred_confidence = req.confidence

        combined_terms = list(dict.fromkeys(existing.ambiguous_terms + req.ambiguous_terms))
        merged[duplicate_idx] = replace(
            existing,
            status=preferred_status,
            evidence=preferred_evidence,
            match_type=preferred_match_type,
            confidence=preferred_confidence,
            ambiguous_terms=combined_terms,
            description=existing.description or req.description,
        )

    return [
        replace(req, id=f"req_{idx:03d}")
        for idx, req in enumerate(merged, start=1)
    ]
