from pydantic import BaseModel, ConfigDict, Field, field_validator

from app.schemas.enums import ProjectType


class AnalyzeRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    text: str = Field(
        ...,
        min_length=20,
        max_length=12000,
        description="Original client project request",
    )
    project_type: ProjectType | None = Field(
        default=None,
        description="Optional user-selected project category",
    )

    @field_validator("text")
    @classmethod
    def validate_text_non_empty(cls, value: str) -> str:
        stripped = value.strip()
        if len(stripped) < 20:
            raise ValueError("Client message must be at least 20 non-whitespace characters.")
        return stripped
