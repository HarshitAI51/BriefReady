from rapidfuzz import fuzz

from app.pipeline.extraction import RawCandidateQuestion


def deduplicate_questions(
    questions: list[RawCandidateQuestion],
    similarity_threshold: int = 85,
) -> list[RawCandidateQuestion]:
    """Remove duplicate or near-duplicate clarification questions."""
    unique: list[RawCandidateQuestion] = []

    for candidate in questions:
        norm = candidate.text.strip().lower().rstrip("?")
        is_dup = any(
            fuzz.token_sort_ratio(norm, existing.text.strip().lower().rstrip("?")) >= similarity_threshold
            for existing in unique
        )
        if not is_dup:
            unique.append(candidate)

    return unique
