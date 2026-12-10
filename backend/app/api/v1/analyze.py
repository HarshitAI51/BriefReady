from fastapi import APIRouter, Depends

from app.config import Settings, get_settings
from app.dependencies import get_model_router
from app.pipeline.orchestrator import PipelineOrchestrator
from app.providers.model_router import ModelRouter
from app.schemas import AnalysisResponse, AnalyzeRequest

router = APIRouter()


def get_orchestrator(
    settings: Settings = Depends(get_settings),
    model_router: ModelRouter = Depends(get_model_router),
) -> PipelineOrchestrator:
    return PipelineOrchestrator(settings=settings, model_router=model_router)


@router.post("/analyze", response_model=AnalysisResponse, summary="Analyze a client message")
async def analyze_message(
    request: AnalyzeRequest,
    orchestrator: PipelineOrchestrator = Depends(get_orchestrator),
) -> AnalysisResponse:
    return await orchestrator.run(request)
