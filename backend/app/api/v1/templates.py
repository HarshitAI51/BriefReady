from fastapi import APIRouter

from app.pipeline.checklist_selector import list_project_templates
from app.schemas import TemplatesResponse

router = APIRouter()


@router.get("/templates", response_model=TemplatesResponse, summary="List supported project categories")
async def get_templates() -> TemplatesResponse:
    return TemplatesResponse(categories=list_project_templates())
