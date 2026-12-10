from dataclasses import dataclass

from rapidfuzz import fuzz


@dataclass(frozen=True)
class MatchResult:
    matched: bool
    quote: str
    start: int
    end: int
    match_type: str  # "exact" | "fuzzy" | "none"
    confidence: float


def find_evidence_match(
    original_text: str,
    quote: str,
    fuzzy_threshold: int = 85,
) -> MatchResult:
    """Find exact substring match first; fall back cautiously to RapidFuzz."""
    cleaned_quote = quote.strip()
    if not cleaned_quote or not original_text:
        return MatchResult(matched=False, quote="", start=-1, end=-1, match_type="none", confidence=0.0)

    # 1. Exact case-sensitive match
    idx = original_text.find(cleaned_quote)
    if idx != -1:
        return MatchResult(
            matched=True,
            quote=original_text[idx : idx + len(cleaned_quote)],
            start=idx,
            end=idx + len(cleaned_quote),
            match_type="exact",
            confidence=1.0,
        )

    # 2. Exact case-insensitive match (preserving original slice)
    lower_idx = original_text.lower().find(cleaned_quote.lower())
    if lower_idx != -1:
        return MatchResult(
            matched=True,
            quote=original_text[lower_idx : lower_idx + len(cleaned_quote)],
            start=lower_idx,
            end=lower_idx + len(cleaned_quote),
            match_type="exact",
            confidence=0.98,
        )

    # 3. Cautious RapidFuzz partial alignment fallback
    alignment = fuzz.partial_ratio_alignment(cleaned_quote.lower(), original_text.lower())
    if alignment is not None and alignment.score >= fuzzy_threshold:
        start = alignment.dest_start
        end = alignment.dest_end
        return MatchResult(
            matched=True,
            quote=original_text[start:end],
            start=start,
            end=end,
            match_type="fuzzy",
            confidence=round(alignment.score / 100.0, 2),
        )

    return MatchResult(matched=False, quote="", start=-1, end=-1, match_type="none", confidence=0.0)
