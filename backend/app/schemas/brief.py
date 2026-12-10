from pydantic import BaseModel, ConfigDict, Field


class ProjectBrief(BaseModel):
    model_config = ConfigDict(extra="forbid")

    overview: str
    confirmed_scope: list[str] = Field(default_factory=list)
    deliverables: list[str] = Field(default_factory=list)
    timeline: str = "To be confirmed"
    client_responsibilities: list[str] = Field(default_factory=list)
    unresolved_items: list[str] = Field(default_factory=list)
