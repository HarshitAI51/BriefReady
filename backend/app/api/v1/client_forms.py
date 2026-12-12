from fastapi import APIRouter, Depends, HTTPException, status

from app.db import repository
from app.dependencies import get_model_router
from app.providers.model_router import ModelRouter
from app.schemas.project import (
    ClientFormSubmitRequest,
    ClientFormViewOut,
    ProjectDetailOut,
)
from app.services.project_ai import reanalyze_with_client_answers

router = APIRouter(prefix="/client")


@router.get("/{share_token}", response_model=ClientFormViewOut)
async def get_client_form(share_token: str) -> ClientFormViewOut:
    project = repository.get_project_by_token(share_token)
    if project is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Client form link not found")
    return ClientFormViewOut(
        project_id=project.id,
        project_name=project.name,
        project_type=project.project_type,
        client_name=project.client_name,
        client_company=project.client_company,
        deadline=project.deadline,
        ai_summary=project.ai_summary,
        link_status=project.link_status,
        submitted_at=project.submitted_at,
        questions=project.questions,
    )


@router.post("/{share_token}/submit", response_model=ProjectDetailOut)
async def submit_client_form(
    share_token: str,
    payload: ClientFormSubmitRequest,
    model_router: ModelRouter = Depends(get_model_router),
) -> ProjectDetailOut:
    project = repository.get_project_by_token(share_token)
    if project is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Client form link not found")

    updated = repository.save_client_submission(project.id, payload.answers)
    assert updated is not None

    clarity_score, ai_summary, analysis = await reanalyze_with_client_answers(
        updated, model_router
    )
    final_project = repository.save_project_analysis(
        project_id=updated.id,
        clarity_score=clarity_score,
        ai_summary=ai_summary,
        analysis=analysis,
        link_status="analyzed",
    )
    assert final_project is not None
    return final_project
