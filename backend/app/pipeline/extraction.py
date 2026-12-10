from dataclasses import dataclass, field
from typing import Any

from app.logging.logger import get_logger
from app.pipeline.preprocess import PreprocessedInput
from app.providers.gemini import GeminiProvider
from app.providers.model_router import ModelRouter
from app.providers.prompts import (
    EXTRACTION_SYSTEM_PROMPT,
    SYSTEM_PROMPT,
    build_extraction_prompt,
    build_extraction_user_prompt,
)
from app.schemas.ai_extraction import AIExtractionResponse
from app.schemas.enums import ProjectType
from app.utils.exceptions import ProviderError

logger = get_logger(__name__)


@dataclass
class RawExtractedRequirement:
    title: str
    description: str
    status: str
    evidence_quote: str
    ambiguous_terms: list[str] = field(default_factory=list)
    category_hint: str = "general"


@dataclass
class RawCandidateQuestion:
    text: str
    category: str
    scope_impact: float
    dependency_impact: float
    timeline_impact: float
    risk_impact: float
    reason: str
    related_requirement_titles: list[str] = field(default_factory=list)


@dataclass
class ExtractionOutput:
    requirements: list[RawExtractedRequirement]
    unresolved_decisions: list[str]
    candidate_questions: list[RawCandidateQuestion]
    provider: str
    model: str
    degraded: bool


class ExtractionService:
    """Standalone extraction service using AIExtractionResponse."""

    def __init__(self, provider: GeminiProvider) -> None:
        self.provider = provider

    async def extract(
        self,
        original_text: str,
        project_type: str,
        checklist: list[dict] | list[str],
    ) -> AIExtractionResponse:
        user_prompt = build_extraction_prompt(
            original_text=original_text,
            project_type=project_type,
            checklist=checklist,
        )
        complete_prompt = SYSTEM_PROMPT + "\n\n" + user_prompt
        return await self.provider.generate_analysis(complete_prompt)


def _clamp_score(value: Any, default: float = 5.0) -> float:
    try:
        num = float(value)
    except (TypeError, ValueError):
        return default
    return max(0.0, min(10.0, num))


def _heuristic_fallback_extraction(
    preprocessed: PreprocessedInput,
    checklist: list[str],
) -> ExtractionOutput:
    """Deterministic fallback when no AI provider is available."""
    requirements: list[RawExtractedRequirement] = []
    for idx, sentence in enumerate(preprocessed.sentences[:8], start=1):
        vague_in_sentence = [
            term for term in preprocessed.vague_phrases if term.lower() in sentence.lower()
        ]
        status = "unclear" if vague_in_sentence else "confirmed"
        requirements.append(
            RawExtractedRequirement(
                title=f"Client statement {idx}",
                description=sentence,
                status=status,
                evidence_quote=sentence,
                ambiguous_terms=vague_in_sentence,
                category_hint="general",
            )
        )

    questions: list[RawCandidateQuestion] = []
    for item in checklist[:5]:
        questions.append(
            RawCandidateQuestion(
                text=f"Could you clarify the requirements for: {item}?",
                category="project_scope",
                scope_impact=7.0,
                dependency_impact=6.5,
                timeline_impact=6.0,
                risk_impact=6.0,
                reason=f"Checklist item '{item}' was not explicitly confirmed in the client message.",
                related_requirement_titles=[],
            )
        )

    return ExtractionOutput(
        requirements=requirements,
        unresolved_decisions=list(checklist[:5]),
        candidate_questions=questions,
        provider="heuristic_fallback",
        model="deterministic",
        degraded=True,
    )


async def extract_requirements(
    preprocessed: PreprocessedInput,
    project_type: ProjectType,
    checklist: list[str],
    model_router: ModelRouter,
) -> ExtractionOutput:
    user_prompt = build_extraction_user_prompt(preprocessed, project_type, checklist)
    try:
        result = await model_router.generate_structured_analysis(
            system_prompt=EXTRACTION_SYSTEM_PROMPT,
            user_prompt=user_prompt,
        )
    except ProviderError as exc:
        logger.warning("Using heuristic fallback extraction: %s", exc.message)
        return _heuristic_fallback_extraction(preprocessed, checklist)

    payload = result.payload
    raw_reqs: list[RawExtractedRequirement] = []
    for item in payload.get("requirements", []):
        if not isinstance(item, dict):
            continue
        title = str(item.get("title", "")).strip()
        if not title:
            continue
        raw_reqs.append(
            RawExtractedRequirement(
                title=title,
                description=str(item.get("description", "")).strip(),
                status=str(item.get("status", "unclear")).strip().lower(),
                evidence_quote=str(item.get("evidence_quote", "")).strip(),
                ambiguous_terms=[str(t).strip() for t in item.get("ambiguous_terms", []) if str(t).strip()],
                category_hint=str(item.get("category_hint", "general")).strip().lower(),
            )
        )

    raw_questions: list[RawCandidateQuestion] = []
    for item in payload.get("candidate_questions", []):
        if not isinstance(item, dict):
            continue
        text = str(item.get("text", "")).strip()
        if not text:
            continue
        raw_questions.append(
            RawCandidateQuestion(
                text=text,
                category=str(item.get("category", "project_scope")).strip().lower(),
                scope_impact=_clamp_score(item.get("scope_impact")),
                dependency_impact=_clamp_score(item.get("dependency_impact")),
                timeline_impact=_clamp_score(item.get("timeline_impact")),
                risk_impact=_clamp_score(item.get("risk_impact")),
                reason=str(item.get("reason", "Clarifies an unresolved project decision.")).strip(),
                related_requirement_titles=[
                    str(t).strip()
                    for t in item.get("related_requirement_titles", [])
                    if str(t).strip()
                ],
            )
        )

    unresolved = [
        str(d).strip()
        for d in payload.get("unresolved_decisions", [])
        if str(d).strip()
    ]

    return ExtractionOutput(
        requirements=raw_reqs,
        unresolved_decisions=unresolved,
        candidate_questions=raw_questions,
        provider=result.provider_name,
        model=result.model_name,
        degraded=result.degraded,
    )
