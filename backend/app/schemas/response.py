from pydantic import BaseModel, ConfigDict, Field

from app.schemas.brief import ProjectBrief
from app.schemas.enums import AnalysisStatus, ProjectType
from app.schemas.question import QuestionGroup
from app.schemas.requirement import Requirement


class AnalysisMetadata(BaseModel):
    model_config = ConfigDict(extra="forbid")

    provider: str
    model: str
    processing_time_ms: int = Field(ge=0)
    degraded: bool = False


class AnalysisResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    analysis_id: str
    project_type: ProjectType
    status: AnalysisStatus
    requirements: list[Requirement]
    question_groups: list[QuestionGroup]
    brief: ProjectBrief
    metadata: AnalysisMetadata


class HealthResponse(BaseModel):
    success: bool = True
    service: str = "BriefReady API"
    status: str = "healthy"


class ProjectTemplateItem(BaseModel):
    id: ProjectType
    name: str
    description: str
    checklist_items: list[str] = Field(default_factory=list)


class TemplatesResponse(BaseModel):
    categories: list[ProjectTemplateItem] = Field(default_factory=list)
