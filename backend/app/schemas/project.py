from typing import Any, Literal
from pydantic import BaseModel, Field

QuestionType = Literal["yes_no", "single_choice", "multi_choice", "text", "approval"]
LinkStatus = Literal["draft", "shared", "submitted", "analyzed"]
MilestoneStatus = Literal["planned", "in_progress", "done"]


class ProjectCreate(BaseModel):
    name: str = Field(..., min_length=2, max_length=160)
    project_type: str = Field(default="Auto-detect", max_length=80)
    client_name: str = Field(default="", max_length=120)
    client_email: str = Field(default="", max_length=160)
    client_company: str = Field(default="", max_length=160)
    deadline: str = Field(default="", max_length=60)
    budget: str = Field(default="", max_length=80)
    client_request: str = Field(..., min_length=5, max_length=12000)
    special_notes: str = Field(default="", max_length=4000)


class ProjectUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=2, max_length=160)
    project_type: str | None = Field(default=None, max_length=80)
    client_name: str | None = Field(default=None, min_length=1, max_length=120)
    client_email: str | None = Field(default=None, max_length=160)
    client_company: str | None = Field(default=None, max_length=160)
    deadline: str | None = Field(default=None, max_length=60)
    budget: str | None = Field(default=None, max_length=80)
    client_request: str | None = Field(default=None, min_length=5, max_length=12000)
    special_notes: str | None = Field(default=None, max_length=4000)
    link_status: LinkStatus | None = None


class QuestionCreate(BaseModel):
    question_text: str = Field(..., min_length=2, max_length=600)
    question_type: QuestionType = "text"
    options: list[str] = Field(default_factory=list)
    is_required: bool = True
    image_url: str = Field(default="", max_length=2000)
    image_caption: str = Field(default="", max_length=300)
    developer_note: str = Field(default="", max_length=500)
    ai_generated: bool = False


class QuestionUpdate(BaseModel):
    question_text: str | None = Field(default=None, min_length=2, max_length=600)
    question_type: QuestionType | None = None
    options: list[str] | None = None
    is_required: bool | None = None
    image_url: str | None = Field(default=None, max_length=2000)
    image_caption: str | None = Field(default=None, max_length=300)
    developer_note: str | None = Field(default=None, max_length=500)
    order_index: int | None = None


class QuestionOut(BaseModel):
    id: str
    project_id: str
    question_text: str
    question_type: QuestionType
    options: list[str] = Field(default_factory=list)
    is_required: bool = True
    image_url: str = ""
    image_caption: str = ""
    developer_note: str = ""
    ai_generated: bool = False
    order_index: int = 0
    client_answer: Any = None
    client_agreed: bool | None = None
    client_comment: str = ""
    answered_at: str | None = None
    created_at: str


class AIQuestionPromptRequest(BaseModel):
    prompt: str = Field(..., min_length=3, max_length=2000)
    replace_existing: bool = False


class AnalyzeProjectRequest(BaseModel):
    auto_generate_questions: bool = True
    replace_ai_questions: bool = True


class ProjectSummaryOut(BaseModel):
    id: str
    name: str
    project_type: str
    client_name: str
    client_email: str
    client_company: str
    deadline: str
    budget: str
    link_status: LinkStatus
    share_token: str
    clarity_score: int
    ai_summary: str
    question_count: int = 0
    answered_count: int = 0
    created_at: str
    updated_at: str
    submitted_at: str | None = None


class ProjectDetailOut(ProjectSummaryOut):
    client_request: str
    special_notes: str
    analysis: dict[str, Any] = Field(default_factory=dict)
    questions: list[QuestionOut] = Field(default_factory=list)


class ClientAnswerItem(BaseModel):
    question_id: str
    answer: Any = None
    agreed: bool | None = None
    comment: str = ""


class ClientFormSubmitRequest(BaseModel):
    answers: list[ClientAnswerItem]


class ClientFormViewOut(BaseModel):
    project_id: str
    project_name: str
    project_type: str
    client_name: str
    client_company: str
    deadline: str
    ai_summary: str
    link_status: LinkStatus
    submitted_at: str | None = None
    questions: list[QuestionOut] = Field(default_factory=list)


class BriefSectionsUpdate(BaseModel):
    overview: str = Field(default="", max_length=4000)
    scope_included: list[str] = Field(default_factory=list)
    out_of_scope: list[str] = Field(default_factory=list)
    deliverables: list[str] = Field(default_factory=list)
    risks_and_assumptions: list[str] = Field(default_factory=list)


class QuestionReorderRequest(BaseModel):
    question_ids: list[str] = Field(..., min_length=1)


class MilestoneItem(BaseModel):
    id: str = Field(default="", max_length=80)
    title: str = Field(..., min_length=2, max_length=200)
    description: str = Field(default="", max_length=1000)
    estimated_days: float = Field(default=1.0, ge=0.25, le=365.0)
    tasks: list[str] = Field(default_factory=list)
    status: MilestoneStatus = "planned"


class MilestonesUpdateRequest(BaseModel):
    milestones: list[MilestoneItem] = Field(default_factory=list)


class ProjectExportOut(BaseModel):
    filename: str
    markdown: str
