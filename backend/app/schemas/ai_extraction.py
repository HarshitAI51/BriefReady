from pydantic import BaseModel, ConfigDict, Field, model_validator

from app.schemas.enums import ProjectType, QuestionCategory, RequirementStatus


class AIRequirement(BaseModel):
    model_config = ConfigDict(extra="forbid")

    title: str = Field(min_length=1, max_length=300)
    description: str = Field(max_length=1000)
    status: RequirementStatus
    evidence_quote: str | None = None

    @model_validator(mode="after")
    def validate_evidence(self) -> "AIRequirement":
        if (
            self.status in (RequirementStatus.CONFIRMED, RequirementStatus.UNCLEAR)
            and not (self.evidence_quote and self.evidence_quote.strip())
        ):
            raise ValueError(
                "Confirmed and unclear requirements must contain evidence."
            )
        if self.status == RequirementStatus.MISSING and self.evidence_quote is not None:
            raise ValueError(
                "Missing requirements must not contain evidence."
            )
        return self


class AIQuestion(BaseModel):
    model_config = ConfigDict(extra="forbid")

    text: str = Field(min_length=5, max_length=500)
    category: QuestionCategory
    related_requirement_titles: list[str] = Field(default_factory=list)


class AIExtractionResponse(BaseModel):
    model_config = ConfigDict(extra="forbid")

    project_type: ProjectType
    requirements: list[AIRequirement]
    clarification_questions: list[AIQuestion]
    vague_terms: list[str] = Field(default_factory=list)
    analysis_notes: list[str] = Field(default_factory=list)
