from collections import defaultdict

from app.schemas.enums import QuestionCategory
from app.schemas.question import ClarificationQuestion, QuestionGroup

_CATEGORY_ALIASES: dict[str, QuestionCategory] = {
    "project_scope": QuestionCategory.PROJECT_SCOPE,
    "scope": QuestionCategory.PROJECT_SCOPE,
    "goals": QuestionCategory.PROJECT_SCOPE,
    "design": QuestionCategory.DESIGN,
    "design_and_branding": QuestionCategory.DESIGN,
    "branding": QuestionCategory.DESIGN,
    "ui": QuestionCategory.DESIGN,
    "ux": QuestionCategory.DESIGN,
    "functionality": QuestionCategory.FUNCTIONALITY,
    "features_and_functionality": QuestionCategory.FUNCTIONALITY,
    "features": QuestionCategory.FUNCTIONALITY,
    "content": QuestionCategory.CONTENT,
    "content_and_assets": QuestionCategory.CONTENT,
    "assets": QuestionCategory.CONTENT,
    "technical": QuestionCategory.TECHNICAL,
    "technical_requirements": QuestionCategory.TECHNICAL,
    "integrations": QuestionCategory.TECHNICAL,
    "timeline": QuestionCategory.TIMELINE,
    "timeline_and_delivery": QuestionCategory.TIMELINE,
    "delivery": QuestionCategory.TIMELINE,
    "deadline": QuestionCategory.TIMELINE,
    "budget": QuestionCategory.BUDGET,
    "pricing": QuestionCategory.BUDGET,
    "responsibilities": QuestionCategory.RESPONSIBILITIES,
    "budget_and_responsibilities": QuestionCategory.RESPONSIBILITIES,
    "other": QuestionCategory.OTHER,
}

CATEGORY_TITLES: dict[QuestionCategory, str] = {
    QuestionCategory.PROJECT_SCOPE: "Project Scope",
    QuestionCategory.DESIGN: "Design and Branding",
    QuestionCategory.FUNCTIONALITY: "Features and Functionality",
    QuestionCategory.CONTENT: "Content and Assets",
    QuestionCategory.TECHNICAL: "Technical Requirements",
    QuestionCategory.TIMELINE: "Timeline and Delivery",
    QuestionCategory.BUDGET: "Budget",
    QuestionCategory.RESPONSIBILITIES: "Client Responsibilities",
    QuestionCategory.OTHER: "Other",
}


def normalize_question_category(raw_category: str, question_text: str = "") -> QuestionCategory:
    """Normalize an AI-suggested category into one of the allowed QuestionCategory clusters."""
    key = raw_category.strip().lower().replace(" ", "_").replace("-", "_")
    if key in _CATEGORY_ALIASES:
        return _CATEGORY_ALIASES[key]

    lowered = question_text.lower()
    if any(w in lowered for w in ("budget", "cost", "price", "payment term")):
        return QuestionCategory.BUDGET
    if any(w in lowered for w in ("who will provide", "responsibility", "owner", "approval")):
        return QuestionCategory.RESPONSIBILITIES
    if any(w in lowered for w in ("deadline", "timeline", "launch", "milestone", "when")):
        return QuestionCategory.TIMELINE
    if any(w in lowered for w in ("logo", "brand", "color", "style", "design", "figma")):
        return QuestionCategory.DESIGN
    if any(w in lowered for w in ("hosting", "domain", "api", "database", "platform", "ios", "android")):
        return QuestionCategory.TECHNICAL
    if any(w in lowered for w in ("copy", "image", "photo", "video", "footage", "asset", "content")):
        return QuestionCategory.CONTENT
    if any(w in lowered for w in ("feature", "payment", "checkout", "login", "search", "function")):
        return QuestionCategory.FUNCTIONALITY
    return QuestionCategory.PROJECT_SCOPE


def group_questions(questions: list[ClarificationQuestion]) -> list[QuestionGroup]:
    """Group prioritized questions by category, ordering groups by highest-priority question."""
    buckets: dict[QuestionCategory, list[ClarificationQuestion]] = defaultdict(list)
    for q in questions:
        buckets[q.category].append(q)

    groups = [
        QuestionGroup(
            category=cat,
            title=CATEGORY_TITLES.get(cat, cat.value.replace("_", " ").title()),
            questions=qs,
        )
        for cat, qs in buckets.items()
    ]
    groups.sort(key=lambda g: max(q.priority_score for q in g.questions), reverse=True)
    return groups
