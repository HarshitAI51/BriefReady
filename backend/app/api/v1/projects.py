import re

from fastapi import APIRouter, Depends, HTTPException, status

from app.db import repository
from app.dependencies import get_model_router
from app.providers.model_router import ModelRouter
from app.schemas.project import (
    AIQuestionPromptRequest,
    AnalyzeProjectRequest,
    BriefSectionsUpdate,
    MilestonesUpdateRequest,
    ProjectCreate,
    ProjectDetailOut,
    ProjectExportOut,
    ProjectSummaryOut,
    ProjectUpdate,
    QuestionCreate,
    QuestionOut,
    QuestionReorderRequest,
    QuestionUpdate,
)
from app.services.project_ai import (
    analyze_project_request,
    build_project_brief_markdown,
    generate_project_milestones,
    generate_questions_from_prompt,
)

router = APIRouter(prefix="/projects")


def _require_project(project_id: str) -> ProjectDetailOut:
    project = repository.get_project(project_id)
    if project is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Project not found")
    return project


@router.get("", response_model=list[ProjectSummaryOut])
async def list_projects() -> list[ProjectSummaryOut]:
    return repository.list_projects()


@router.post("", response_model=ProjectDetailOut, status_code=status.HTTP_201_CREATED)
async def create_project(payload: ProjectCreate) -> ProjectDetailOut:
    return repository.create_project(payload)


@router.get("/{project_id}", response_model=ProjectDetailOut)
async def get_project(project_id: str) -> ProjectDetailOut:
    return _require_project(project_id)


@router.patch("/{project_id}", response_model=ProjectDetailOut)
async def update_project(project_id: str, payload: ProjectUpdate) -> ProjectDetailOut:
    updated = repository.update_project(project_id, payload)
    if updated is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Project not found")
    return updated


@router.delete("/{project_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_project(project_id: str) -> None:
    if not repository.delete_project(project_id):
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Project not found")


@router.post("/{project_id}/analyze", response_model=ProjectDetailOut)
async def analyze_project(
    project_id: str,
    payload: AnalyzeProjectRequest = AnalyzeProjectRequest(),
    model_router: ModelRouter = Depends(get_model_router),
) -> ProjectDetailOut:
    project = _require_project(project_id)
    clarity_score, ai_summary, analysis, suggested_questions, extracted_meta = (
        await analyze_project_request(project, model_router)
    )

    updates: dict[str, str] = {}
    if (not project.project_type or project.project_type.lower() == "auto-detect") and extracted_meta.get("project_type"):
        updates["project_type"] = extracted_meta["project_type"]
    for field in ("client_name", "client_company", "client_email", "deadline", "budget"):
        if not getattr(project, field) and extracted_meta.get(field):
            updates[field] = extracted_meta[field]
    if updates:
        repository.update_project(project_id, ProjectUpdate(**updates))

    repository.save_project_analysis(
        project_id=project_id,
        clarity_score=clarity_score,
        ai_summary=ai_summary,
        analysis=analysis,
    )
    if payload.auto_generate_questions and suggested_questions:
        if payload.replace_ai_questions:
            repository.replace_ai_questions(project_id, suggested_questions)
        else:
            for q in suggested_questions:
                repository.add_question(project_id, q)

    return _require_project(project_id)


@router.post("/{project_id}/ai-questions", response_model=list[QuestionOut])
async def ai_generate_questions(
    project_id: str,
    payload: AIQuestionPromptRequest,
    model_router: ModelRouter = Depends(get_model_router),
) -> list[QuestionOut]:
    project = _require_project(project_id)
    generated = await generate_questions_from_prompt(project, payload.prompt, model_router)
    if payload.replace_existing:
        result = repository.replace_ai_questions(project_id, generated)
    else:
        for q in generated:
            repository.add_question(project_id, q)
        result = _require_project(project_id).questions
    if project.link_status in ("submitted", "analyzed"):
        repository.update_project(project_id, ProjectUpdate(link_status="shared"))
    return result


@router.post("/{project_id}/questions", response_model=QuestionOut, status_code=status.HTTP_201_CREATED)
async def add_question(project_id: str, payload: QuestionCreate) -> QuestionOut:
    project = _require_project(project_id)
    created = repository.add_question(project_id, payload)
    if project.link_status in ("submitted", "analyzed"):
        repository.update_project(project_id, ProjectUpdate(link_status="shared"))
    return created


@router.patch("/{project_id}/questions/{question_id}", response_model=QuestionOut)
async def update_question(
    project_id: str, question_id: str, payload: QuestionUpdate
) -> QuestionOut:
    project = _require_project(project_id)
    updated = repository.update_question(project_id, question_id, payload)
    if updated is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Question not found")
    if project.link_status in ("submitted", "analyzed"):
        repository.update_project(project_id, ProjectUpdate(link_status="shared"))
    return updated


@router.delete("/{project_id}/questions/{question_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_question(project_id: str, question_id: str) -> None:
    _require_project(project_id)
    if not repository.delete_question(project_id, question_id):
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Question not found")


@router.post("/{project_id}/share", response_model=ProjectDetailOut)
async def mark_project_shared(project_id: str) -> ProjectDetailOut:
    project = _require_project(project_id)
    if project.link_status == "draft":
        updated = repository.update_project(project_id, ProjectUpdate(link_status="shared"))
        assert updated is not None
        return updated
    return project


@router.post("/{project_id}/reactivate", response_model=ProjectDetailOut)
async def reactivate_client_form(project_id: str) -> ProjectDetailOut:
    _require_project(project_id)
    updated = repository.update_project(project_id, ProjectUpdate(link_status="shared"))
    assert updated is not None
    return updated


@router.patch("/{project_id}/brief", response_model=ProjectDetailOut)
async def update_brief_sections(
    project_id: str, payload: BriefSectionsUpdate
) -> ProjectDetailOut:
    updated = repository.update_project_brief(project_id, payload)
    if updated is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Project not found")
    return updated


@router.get("/{project_id}/export", response_model=ProjectExportOut)
async def export_project_brief(project_id: str) -> ProjectExportOut:
    project = _require_project(project_id)
    slug = re.sub(r"[^a-z0-9]+", "-", project.name.lower()).strip("-") or "project"
    return ProjectExportOut(
        filename=f"{slug}-brief.md",
        markdown=build_project_brief_markdown(project),
    )


@router.post("/{project_id}/questions/reorder", response_model=list[QuestionOut])
async def reorder_project_questions(
    project_id: str, payload: QuestionReorderRequest
) -> list[QuestionOut]:
    _require_project(project_id)
    return repository.reorder_questions(project_id, payload.question_ids)


@router.post("/{project_id}/milestones/generate", response_model=ProjectDetailOut)
async def generate_milestones(
    project_id: str,
    model_router: ModelRouter = Depends(get_model_router),
) -> ProjectDetailOut:
    project = _require_project(project_id)
    milestones = await generate_project_milestones(project, model_router)
    updated = repository.update_project_milestones(project_id, milestones)
    assert updated is not None
    return updated


@router.patch("/{project_id}/milestones", response_model=ProjectDetailOut)
async def update_milestones(
    project_id: str, payload: MilestonesUpdateRequest
) -> ProjectDetailOut:
    updated = repository.update_project_milestones(project_id, payload.milestones)
    if updated is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Project not found")
    return updated
