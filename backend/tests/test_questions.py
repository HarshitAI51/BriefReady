from app.pipeline.deduplicator import deduplicate_questions
from app.pipeline.evidence_validator import ValidatedRequirement
from app.pipeline.extraction import RawCandidateQuestion
from app.pipeline.question_clusterer import group_questions, normalize_question_category
from app.pipeline.question_generator import prepare_candidate_questions
from app.schemas.enums import Priority, QuestionCategory, RequirementStatus
from app.schemas.question import ClarificationQuestion


def test_question_deduplication_removes_near_duplicates() -> None:
    questions = [
        RawCandidateQuestion(
            text="What payment methods should be supported?",
            category="functionality",
            scope_impact=8,
            dependency_impact=8,
            timeline_impact=6,
            risk_impact=7,
            reason="Affects checkout.",
        ),
        RawCandidateQuestion(
            text="What payment methods should be supported",
            category="functionality",
            scope_impact=8,
            dependency_impact=8,
            timeline_impact=6,
            risk_impact=7,
            reason="Duplicate.",
        ),
    ]
    unique = deduplicate_questions(questions)
    assert len(unique) == 1


def test_category_normalization_maps_to_allowed_clusters() -> None:
    assert normalize_question_category("functionality") == QuestionCategory.FUNCTIONALITY
    assert normalize_question_category("unknown", "What is the launch deadline?") == QuestionCategory.TIMELINE


def test_prepare_candidate_questions_fills_unclear_requirement_gaps() -> None:
    reqs = [
        ValidatedRequirement(
            id="req_001",
            title="Launch deadline",
            description=None,
            status=RequirementStatus.MISSING,
            evidence=None,
        )
    ]
    result = prepare_candidate_questions([], reqs)
    assert len(result) == 1
    assert "Launch deadline" in result[0].text


def test_group_questions_clusters_by_category() -> None:
    qs = [
        ClarificationQuestion(
            id="q_001",
            text="How many products?",
            category=QuestionCategory.PROJECT_SCOPE,
            linked_requirement_ids=[],
            priority=Priority.HIGH,
            priority_score=8.5,
            priority_reason="Affects scope.",
        ),
        ClarificationQuestion(
            id="q_002",
            text="Do you have brand colors?",
            category=QuestionCategory.DESIGN,
            linked_requirement_ids=[],
            priority=Priority.MEDIUM,
            priority_score=6.0,
            priority_reason="Affects design.",
        ),
    ]
    groups = group_questions(qs)
    assert len(groups) == 2
    assert groups[0].category == QuestionCategory.PROJECT_SCOPE
    assert groups[0].title == "Project Scope"
