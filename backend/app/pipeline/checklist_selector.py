import json
from functools import lru_cache
from pathlib import Path

from app.pipeline.classifier import load_project_categories
from app.schemas.enums import ProjectType
from app.schemas.response import ProjectTemplateItem

CHECKLISTS_DIR = Path(__file__).resolve().parent.parent / "data" / "checklists"


@lru_cache
def select_checklist(project_type: ProjectType) -> list[str]:
    """Load the domain checklist for a given ProjectType, falling back to generic."""
    candidate = CHECKLISTS_DIR / f"{project_type.value}.json"
    if not candidate.exists():
        candidate = CHECKLISTS_DIR / "generic.json"
    with candidate.open("r", encoding="utf-8") as f:
        data = json.load(f)
    if isinstance(data, list):
        return [str(item.get("decision", "")).strip() for item in data if item.get("decision")]
    return data.get("items", [])


def list_project_templates() -> list[ProjectTemplateItem]:
    templates: list[ProjectTemplateItem] = []
    for cat in load_project_categories():
        ptype = ProjectType(cat["id"])
        templates.append(
            ProjectTemplateItem(
                id=ptype,
                name=cat["name"],
                description=cat["description"],
                checklist_items=select_checklist(ptype),
            )
        )
    return templates
