from app.pipeline.evidence_validator import ValidatedRequirement
from app.pipeline.extraction import RawCandidateQuestion
from app.schemas.enums import RequirementStatus


def prepare_candidate_questions(
    ai_questions: list[RawCandidateQuestion],
    requirements: list[ValidatedRequirement],
) -> list[RawCandidateQuestion]:
    """Validate AI-proposed questions against real gaps and synthesize missing-gap questions if needed."""
    gap_titles = {
        req.title.lower(): req.title
        for req in requirements
        if req.status in (RequirementStatus.UNCLEAR, RequirementStatus.MISSING)
    }
    valid_questions: list[RawCandidateQuestion] = [
        q for q in ai_questions if len(q.text.strip()) >= 5
    ]

    covered_text = " ".join(q.text.lower() for q in valid_questions)
    for lower_title, title in gap_titles.items():
        if lower_title not in covered_text:
            valid_questions.append(
                RawCandidateQuestion(
                    text=f"Could you clarify the specific requirements for {title}?",
                    category="project_scope",
                    scope_impact=7.0,
                    dependency_impact=6.5,
                    timeline_impact=5.5,
                    risk_impact=6.0,
                    reason=f"Requirement '{title}' is currently unclear or missing details.",
                    related_requirement_titles=[title],
                )
            )

    return valid_questions
