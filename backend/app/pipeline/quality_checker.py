from app.pipeline.evidence_validator import ValidatedRequirement
from app.schemas.brief import ProjectBrief
from app.schemas.enums import RequirementStatus
from app.schemas.question import QuestionGroup


def run_quality_checks(
    requirements: list[ValidatedRequirement],
    question_groups: list[QuestionGroup],
    brief: ProjectBrief,
    degraded: bool,
) -> list[str]:
    """Run final deterministic invariants and return any non-fatal quality warnings."""
    warnings: list[str] = []

    if degraded:
        warnings.append(
            "Analysis ran in degraded/fallback mode; review requirements and questions carefully."
        )

    for req in requirements:
        if req.status == RequirementStatus.CONFIRMED:
            if req.evidence is None or req.match_type != "exact":
                warnings.append(f"Requirement {req.id} is marked confirmed without exact evidence.")

    if not requirements:
        warnings.append("No requirements were extracted from the client message.")

    if not question_groups:
        warnings.append("No clarification questions were generated.")

    if not brief.overview.strip():
        warnings.append("Generated project brief overview is empty.")

    return warnings
