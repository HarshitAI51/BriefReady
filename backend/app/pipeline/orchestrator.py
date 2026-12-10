import time
import uuid

from app.config import Settings
from app.logging.logger import get_logger
from app.pipeline.brief_builder import build_brief
from app.pipeline.checklist_selector import select_checklist
from app.pipeline.classifier import classify_project
from app.pipeline.deduplicator import deduplicate_questions
from app.pipeline.evidence_validator import validate_evidence
from app.pipeline.extraction import extract_requirements
from app.pipeline.preprocess import preprocess_input
from app.pipeline.prioritizer import prioritize_questions
from app.pipeline.quality_checker import run_quality_checks
from app.pipeline.question_clusterer import group_questions
from app.pipeline.question_generator import prepare_candidate_questions
from app.pipeline.requirement_merger import merge_requirements
from app.pipeline.semantic_validator import validate_semantics
from app.providers.model_router import ModelRouter
from app.schemas import AnalysisMetadata, AnalysisResponse, AnalysisStatus, AnalyzeRequest

logger = get_logger(__name__)


class PipelineOrchestrator:
    """Runs the 9-stage BriefReady analysis pipeline."""

    def __init__(self, settings: Settings, model_router: ModelRouter) -> None:
        self.settings = settings
        self.model_router = model_router

    async def run(self, request: AnalyzeRequest) -> AnalysisResponse:
        started_at = time.perf_counter()

        # 1. Input preprocessing
        preprocessed = preprocess_input(
            raw_text=request.text,
            min_length=self.settings.min_input_length,
            max_length=self.settings.max_input_length,
        )

        # 2. Project classification
        classification = classify_project(
            text=preprocessed.original_text,
            explicit_type=request.project_type,
        )

        # 3. Relevant checklist selection
        checklist = select_checklist(classification.project_type)

        # 4. AI requirement extraction + candidate question generation
        extracted = await extract_requirements(
            preprocessed=preprocessed,
            project_type=classification.project_type,
            checklist=checklist,
            model_router=self.model_router,
        )

        # 5. Evidence verification and semantic validation
        evidence_checked = validate_evidence(
            raw_requirements=extracted.requirements,
            original_text=preprocessed.original_text,
            fuzzy_threshold=self.settings.fuzzy_match_threshold,
        )
        semantically_checked = validate_semantics(evidence_checked, preprocessed)

        # 6. Requirement merging and deduplication
        merged_requirements = merge_requirements(semantically_checked)

        # 7. Question validation, deduplication, clustering, and prioritization
        candidate_questions = prepare_candidate_questions(
            ai_questions=extracted.candidate_questions,
            requirements=merged_requirements,
        )
        unique_questions = deduplicate_questions(candidate_questions)
        prioritized_questions = prioritize_questions(unique_questions, merged_requirements)
        question_groups = group_questions(prioritized_questions)

        # 8. Deterministic brief generation
        brief = build_brief(
            project_type=classification.project_type,
            preprocessed=preprocessed,
            requirements=merged_requirements,
            unresolved_decisions=extracted.unresolved_decisions,
        )

        # 9. Final quality checks
        warnings = run_quality_checks(
            requirements=merged_requirements,
            question_groups=question_groups,
            brief=brief,
            degraded=extracted.degraded,
        )
        for warning in warnings:
            logger.info("Quality check: %s", warning)

        elapsed_ms = int((time.perf_counter() - started_at) * 1000)
        status = AnalysisStatus.DEGRADED if extracted.degraded else AnalysisStatus.COMPLETED
        analysis_id = f"analysis_{uuid.uuid4().hex[:8]}"

        return AnalysisResponse(
            analysis_id=analysis_id,
            project_type=classification.project_type,
            status=status,
            requirements=[req.to_schema() for req in merged_requirements],
            question_groups=question_groups,
            brief=brief,
            metadata=AnalysisMetadata(
                provider=extracted.provider,
                model=extracted.model,
                processing_time_ms=elapsed_ms,
                degraded=extracted.degraded,
            ),
        )
