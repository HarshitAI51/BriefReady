from app.pipeline.evidence_validator import ValidatedRequirement
from app.pipeline.extraction import RawCandidateQuestion
from app.pipeline.question_clusterer import normalize_question_category
from app.schemas.question import ClarificationQuestion
from app.utils.scoring import assign_priority_level, calculate_priority_score


def prioritize_questions(
    candidates: list[RawCandidateQuestion],
    requirements: list[ValidatedRequirement],
) -> list[ClarificationQuestion]:
    """Cluster, score, and sort clarification questions by descending priority score."""
    title_to_id = {req.title.strip().lower(): req.id for req in requirements}
    scored: list[ClarificationQuestion] = []

    for candidate in candidates:
        score = calculate_priority_score(
            scope_impact=candidate.scope_impact,
            dependency_impact=candidate.dependency_impact,
            timeline_impact=candidate.timeline_impact,
            risk_impact=candidate.risk_impact,
        )
        priority = assign_priority_level(score)
        category = normalize_question_category(candidate.category, candidate.text)
        linked_ids = [
            title_to_id[t.strip().lower()]
            for t in candidate.related_requirement_titles
            if t.strip().lower() in title_to_id
        ]

        scored.append(
            ClarificationQuestion(
                id="q_000",
                text=candidate.text,
                category=category,
                linked_requirement_ids=linked_ids,
                priority=priority,
                priority_score=score,
                priority_reason=candidate.reason,
            )
        )

    scored.sort(key=lambda q: q.priority_score, reverse=True)
    return [
        q.model_copy(update={"id": f"q_{idx:03d}"})
        for idx, q in enumerate(scored, start=1)
    ]
