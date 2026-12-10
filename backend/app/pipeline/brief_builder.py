from app.pipeline.evidence_validator import ValidatedRequirement
from app.pipeline.preprocess import PreprocessedInput
from app.schemas.brief import ProjectBrief
from app.schemas.enums import ProjectType, RequirementStatus

TO_BE_CONFIRMED = "To be confirmed"

_PROJECT_LABELS: dict[ProjectType, str] = {
    ProjectType.WEBSITE: "Website Development",
    ProjectType.UI_UX: "UI/UX Design",
    ProjectType.MOBILE_APP: "Mobile Application",
    ProjectType.GRAPHIC_DESIGN: "Graphic Design",
    ProjectType.VIDEO_EDITING: "Video Editing",
    ProjectType.GENERIC: "General Project",
}


def build_brief(
    project_type: ProjectType,
    preprocessed: PreprocessedInput,
    requirements: list[ValidatedRequirement],
    unresolved_decisions: list[str],
) -> ProjectBrief:
    """Deterministically build a structured ProjectBrief from verified analysis."""
    label = _PROJECT_LABELS.get(project_type, "General Project")
    confirmed = [r for r in requirements if r.status == RequirementStatus.CONFIRMED]
    unclear = [r for r in requirements if r.status == RequirementStatus.UNCLEAR]
    missing = [r for r in requirements if r.status == RequirementStatus.MISSING]

    overview = (
        f"{label} project with {len(confirmed)} confirmed requirement(s), "
        f"{len(unclear)} unclear item(s), and {len(missing)} missing item(s)."
    )

    confirmed_scope = [r.title for r in confirmed]
    deliverables = [f"{r.title} ({r.status.value})" for r in requirements]

    has_vague_deadline = any(
        d.lower() in ("asap", "soon", "urgent") for d in preprocessed.deadlines
    )
    if preprocessed.dates and not has_vague_deadline:
        timeline = ", ".join(preprocessed.dates)
    else:
        timeline = TO_BE_CONFIRMED

    client_responsibilities = [
        r.title
        for r in requirements
        if r.category_hint in ("content", "assets", "budget")
    ]

    unresolved = list(
        dict.fromkeys(
            unresolved_decisions
            + [r.title for r in unclear]
            + [r.title for r in missing]
        )
    )

    return ProjectBrief(
        overview=overview,
        confirmed_scope=confirmed_scope,
        deliverables=deliverables,
        timeline=timeline,
        client_responsibilities=client_responsibilities,
        unresolved_items=unresolved,
    )
