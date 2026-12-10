import json
import re
from functools import lru_cache
from pathlib import Path

DATA_DIR = Path(__file__).resolve().parent.parent / "data"

_SENTENCE_SPLIT_RE = re.compile(r"(?<=[.!?])\s+|\n+")
_DATE_RE = re.compile(
    r"\b(?:\d{1,2}[/-]\d{1,2}(?:[/-]\d{2,4})?|"
    r"(?:jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\s+\d{1,2}(?:,\s*\d{4})?|"
    r"(?:next|this)\s+(?:week|month|monday|tuesday|wednesday|thursday|friday)|"
    r"in\s+\d+\s+(?:days?|weeks?|months?))\b",
    re.IGNORECASE,
)
_CURRENCY_RE = re.compile(
    r"(?:[$€£¥₹]\s?\d+(?:,\d{3})*(?:\.\d+)?|\b\d+(?:,\d{3})*(?:\.\d+)?\s?(?:usd|eur|gbp|inr|dollars?)\b)",
    re.IGNORECASE,
)
_NUMBER_RE = re.compile(r"\b\d+(?:\.\d+)?\b")
_DEADLINE_RE = re.compile(
    r"\b(?:deadline|due|launch|by\s+\w+|asap|urgent|end\s+of\s+(?:week|month|quarter))\b",
    re.IGNORECASE,
)


@lru_cache
def load_vague_terms() -> list[str]:
    path = DATA_DIR / "vague_terms.json"
    with path.open("r", encoding="utf-8") as f:
        return json.load(f).get("vague_terms", [])


def split_sentences(text: str) -> list[str]:
    return [s.strip() for s in _SENTENCE_SPLIT_RE.split(text.strip()) if s.strip()]


def extract_signals(text: str) -> dict[str, list[str]]:
    return {
        "dates": sorted(set(_DATE_RE.findall(text))),
        "currencies": sorted(set(_CURRENCY_RE.findall(text))),
        "numbers": sorted(set(_NUMBER_RE.findall(text))),
        "deadlines": sorted(set(_DEADLINE_RE.findall(text))),
    }


def detect_vague_phrases(text: str) -> list[str]:
    lowered = text.lower()
    found: list[str] = []
    for term in load_vague_terms():
        pattern = rf"\b{re.escape(term.lower())}\b"
        if re.search(pattern, lowered):
            found.append(term)
    return found
