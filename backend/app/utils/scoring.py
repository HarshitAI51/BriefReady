from app.schemas.enums import Priority


def calculate_priority_score(
    scope_impact: float,
    dependency_impact: float,
    timeline_impact: float,
    risk_impact: float,
) -> float:
    """P = 0.35S + 0.30D + 0.20T + 0.15R"""
    score = (
        0.35 * scope_impact
        + 0.30 * dependency_impact
        + 0.20 * timeline_impact
        + 0.15 * risk_impact
    )
    return round(max(0.0, min(10.0, score)), 2)


def assign_priority_level(score: float) -> Priority:
    if score >= 7.5:
        return Priority.HIGH
    if score >= 4.5:
        return Priority.MEDIUM
    return Priority.LOW
