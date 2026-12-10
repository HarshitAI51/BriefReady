from app.pipeline.extraction import RawCandidateQuestion
from app.pipeline.prioritizer import prioritize_questions
from app.schemas.enums import Priority
from app.utils.scoring import assign_priority_level, calculate_priority_score


def test_priority_formula_and_thresholds() -> None:
    score = calculate_priority_score(10, 8, 6, 8)
    assert score == 8.3
    assert assign_priority_level(8.3) == Priority.HIGH
    assert assign_priority_level(6.0) == Priority.MEDIUM
    assert assign_priority_level(3.0) == Priority.LOW


def test_prioritize_questions_sorts_descending() -> None:
    candidates = [
        RawCandidateQuestion(
            text="Low priority question?",
            category="content",
            scope_impact=2,
            dependency_impact=2,
            timeline_impact=2,
            risk_impact=2,
            reason="Minor detail",
        ),
        RawCandidateQuestion(
            text="High priority question?",
            category="project_scope",
            scope_impact=9,
            dependency_impact=9,
            timeline_impact=8,
            risk_impact=8,
            reason="Critical scope",
        ),
    ]
    sorted_qs = prioritize_questions(candidates, requirements=[])
    assert sorted_qs[0].priority == Priority.HIGH
    assert sorted_qs[0].id == "q_001"
    assert sorted_qs[1].priority == Priority.LOW
    assert sorted_qs[1].id == "q_002"
