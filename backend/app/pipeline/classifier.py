import json
import re
from dataclasses import dataclass
from functools import lru_cache
from pathlib import Path

from app.schemas.enums import ProjectType

DATA_DIR = Path(__file__).resolve().parent.parent / "data"


@dataclass(frozen=True)
class ClassificationResult:
    project_type: ProjectType
    source: str
    confidence: float


@lru_cache
def load_project_categories() -> list[dict]:
    path = DATA_DIR / "project_categories.json"
    with path.open("r", encoding="utf-8") as f:
        return json.load(f).get("categories", [])


def classify_project(
    text: str,
    explicit_type: ProjectType | None = None,
) -> ClassificationResult:
    """Classify project category using explicit override or deterministic keyword rules."""
    if explicit_type is not None:
        return ClassificationResult(
            project_type=explicit_type,
            source="user_selected",
            confidence=1.0,
        )

    lowered = text.lower()
    best_type = ProjectType.GENERIC
    best_hits = 0

    for category in load_project_categories():
        cat_id = category["id"]
        if cat_id == ProjectType.GENERIC.value:
            continue
        keywords = category.get("keywords", [])
        hits = sum(
            1 for kw in keywords if re.search(rf"\b{re.escape(kw.lower())}\b", lowered)
        )
        if hits > best_hits:
            best_hits = hits
            best_type = ProjectType(cat_id)

    if best_hits == 0:
        return ClassificationResult(
            project_type=ProjectType.GENERIC,
            source="fallback_generic",
            confidence=0.3,
        )

    confidence = min(1.0, 0.5 + 0.15 * best_hits)
    return ClassificationResult(
        project_type=best_type,
        source="keyword_rules",
        confidence=round(confidence, 2),
    )
