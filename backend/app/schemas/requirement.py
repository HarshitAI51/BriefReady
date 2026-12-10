from pydantic import BaseModel, ConfigDict, Field, model_validator

from app.schemas.enums import RequirementStatus


class Evidence(BaseModel):
    model_config = ConfigDict(extra="forbid")

    quote: str = Field(min_length=1)
    start: int = Field(ge=0)
    end: int = Field(gt=0)


class Requirement(BaseModel):
    model_config = ConfigDict(extra="forbid")

    id: str
    title: str = Field(min_length=1, max_length=300)
    description: str | None = None
    status: RequirementStatus
    evidence: Evidence | None = None

    @model_validator(mode="after")
    def validate_evidence(self) -> "Requirement":
        if (
            self.status in (RequirementStatus.CONFIRMED, RequirementStatus.UNCLEAR)
            and self.evidence is None
        ):
            raise ValueError(
                f"Requirement '{self.id}' with status '{self.status.value}' must include evidence."
            )
        return self
