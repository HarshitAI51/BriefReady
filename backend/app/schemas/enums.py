from enum import Enum


class ProjectType(str, Enum):
    GENERIC = "generic"
    WEBSITE = "website"
    MOBILE_APP = "mobile_app"
    UI_UX = "ui_ux"
    GRAPHIC_DESIGN = "graphic_design"
    VIDEO_EDITING = "video_editing"


class RequirementStatus(str, Enum):
    CONFIRMED = "confirmed"
    UNCLEAR = "unclear"
    MISSING = "missing"


class QuestionCategory(str, Enum):
    PROJECT_SCOPE = "project_scope"
    DESIGN = "design"
    FUNCTIONALITY = "functionality"
    CONTENT = "content"
    TECHNICAL = "technical"
    TIMELINE = "timeline"
    BUDGET = "budget"
    RESPONSIBILITIES = "responsibilities"
    OTHER = "other"


class Priority(str, Enum):
    HIGH = "high"
    MEDIUM = "medium"
    LOW = "low"


class AnalysisStatus(str, Enum):
    COMPLETED = "completed"
    DEGRADED = "degraded"
