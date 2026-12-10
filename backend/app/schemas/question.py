from pydantic import BaseModel, ConfigDict, Field

from app.schemas.enums import Priority, QuestionCategory


class ClarificationQuestion(BaseModel):
    model_config = ConfigDict(extra="forbid")

    id: str
    text: str = Field(min_length=5, max_length=500)
    category: QuestionCategory
    linked_requirement_ids: list[str] = Field(default_factory=list)
    priority: Priority
    priority_score: float = Field(ge=0, le=10)
    priority_reason: str = Field(min_length=1, max_length=500)


class QuestionGroup(BaseModel):
    model_config = ConfigDict(extra="forbid")

    category: QuestionCategory
    title: str
    questions: list[ClarificationQuestion] = Field(default_factory=list)
