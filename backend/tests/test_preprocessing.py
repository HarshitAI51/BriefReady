import pytest

from app.pipeline.classifier import classify_project
from app.pipeline.preprocess import preprocess_input
from app.schemas.enums import ProjectType
from app.utils.exceptions import InputValidationError


def test_preprocess_rejects_short_input() -> None:
    with pytest.raises(InputValidationError):
        preprocess_input("hi there", min_length=10)


def test_preprocess_preserves_original_and_extracts_signals() -> None:
    text = "We need a modern website by May 15. Budget is $5,000. Finish ASAP."
    result = preprocess_input(text)
    assert result.original_text == text
    assert len(result.sentences) == 3
    assert "$5,000" in result.currencies
    assert "May 15" in result.dates
    assert "modern" in result.vague_phrases
    assert "asap" in result.vague_phrases


def test_classifier_detects_website_and_respects_override() -> None:
    auto = classify_project("I need an e-commerce website with product pages and checkout.")
    assert auto.project_type == ProjectType.WEBSITE
    assert auto.source == "keyword_rules"

    override = classify_project("Some generic text", explicit_type=ProjectType.VIDEO_EDITING)
    assert override.project_type == ProjectType.VIDEO_EDITING
    assert override.source == "user_selected"
