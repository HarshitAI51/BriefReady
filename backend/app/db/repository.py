import json
import secrets
import uuid
from datetime import datetime, timezone
from typing import Any

from app.db.database import get_connection
from app.schemas.project import (
    BriefSectionsUpdate,
    ClientAnswerItem,
    MilestoneItem,
    ProjectCreate,
    ProjectDetailOut,
    ProjectSummaryOut,
    ProjectUpdate,
    QuestionCreate,
    QuestionOut,
    QuestionUpdate,
)


def _utc_now() -> str:
    return datetime.now(timezone.utc).isoformat()


def _row_to_question(row: Any) -> QuestionOut:
    try:
        options = json.loads(row["options_json"] or "[]")
    except json.JSONDecodeError:
        options = []
    try:
        client_answer = json.loads(row["client_answer_json"] or "null")
    except json.JSONDecodeError:
        client_answer = None

    agreed_raw = row["client_agreed"]
    client_agreed = None if agreed_raw is None else bool(agreed_raw)

    return QuestionOut(
        id=row["id"],
        project_id=row["project_id"],
        question_text=row["question_text"],
        question_type=row["question_type"],
        options=options if isinstance(options, list) else [],
        is_required=bool(row["is_required"]),
        image_url=row["image_url"] or "",
        image_caption=row["image_caption"] or "",
        developer_note=row["developer_note"] or "",
        ai_generated=bool(row["ai_generated"]),
        order_index=row["order_index"],
        client_answer=client_answer,
        client_agreed=client_agreed,
        client_comment=row["client_comment"] or "",
        answered_at=row["answered_at"],
        created_at=row["created_at"],
    )


def _row_to_project_summary(row: Any, q_count: int = 0, a_count: int = 0) -> ProjectSummaryOut:
    return ProjectSummaryOut(
        id=row["id"],
        name=row["name"],
        project_type=row["project_type"],
        client_name=row["client_name"],
        client_email=row["client_email"],
        client_company=row["client_company"],
        deadline=row["deadline"],
        budget=row["budget"],
        link_status=row["link_status"],
        share_token=row["share_token"],
        clarity_score=row["clarity_score"],
        ai_summary=row["ai_summary"],
        question_count=q_count,
        answered_count=a_count,
        created_at=row["created_at"],
        updated_at=row["updated_at"],
        submitted_at=row["submitted_at"],
    )


def list_projects() -> list[ProjectSummaryOut]:
    with get_connection() as conn:
        rows = conn.execute(
            """
            SELECT p.*,
                   COUNT(q.id) AS question_count,
                   SUM(CASE WHEN q.answered_at IS NOT NULL THEN 1 ELSE 0 END) AS answered_count
            FROM projects p
            LEFT JOIN questions q ON q.project_id = p.id
            GROUP BY p.id
            ORDER BY p.updated_at DESC
            """
        ).fetchall()
        return [
            _row_to_project_summary(
                row,
                q_count=row["question_count"] or 0,
                a_count=row["answered_count"] or 0,
            )
            for row in rows
        ]


def create_project(data: ProjectCreate) -> ProjectDetailOut:
    now = _utc_now()
    project_id = str(uuid.uuid4())
    share_token = secrets.token_urlsafe(8).replace("-", "").replace("_", "")[:12]

    with get_connection() as conn:
        conn.execute(
            """
            INSERT INTO projects (
                id, name, project_type, client_name, client_email, client_company,
                deadline, budget, client_request, special_notes, share_token,
                link_status, clarity_score, ai_summary, analysis_json,
                created_at, updated_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'draft', 0, '', '{}', ?, ?)
            """,
            (
                project_id,
                data.name.strip(),
                data.project_type.strip() or "Auto-detect",
                data.client_name.strip(),
                data.client_email.strip(),
                data.client_company.strip(),
                data.deadline.strip(),
                data.budget.strip(),
                data.client_request.strip(),
                data.special_notes.strip(),
                share_token,
                now,
                now,
            ),
        )
    project = get_project(project_id)
    assert project is not None
    return project


def get_project(project_id: str) -> ProjectDetailOut | None:
    with get_connection() as conn:
        row = conn.execute("SELECT * FROM projects WHERE id = ?", (project_id,)).fetchone()
        if row is None:
            return None
        q_rows = conn.execute(
            "SELECT * FROM questions WHERE project_id = ? ORDER BY order_index ASC, created_at ASC",
            (project_id,),
        ).fetchall()
        questions = [_row_to_question(q) for q in q_rows]
        answered_count = sum(1 for q in questions if q.answered_at is not None)
        try:
            analysis = json.loads(row["analysis_json"] or "{}")
        except json.JSONDecodeError:
            analysis = {}

        return ProjectDetailOut(
            id=row["id"],
            name=row["name"],
            project_type=row["project_type"],
            client_name=row["client_name"],
            client_email=row["client_email"],
            client_company=row["client_company"],
            deadline=row["deadline"],
            budget=row["budget"],
            link_status=row["link_status"],
            share_token=row["share_token"],
            clarity_score=row["clarity_score"],
            ai_summary=row["ai_summary"],
            question_count=len(questions),
            answered_count=answered_count,
            created_at=row["created_at"],
            updated_at=row["updated_at"],
            submitted_at=row["submitted_at"],
            client_request=row["client_request"],
            special_notes=row["special_notes"],
            analysis=analysis if isinstance(analysis, dict) else {},
            questions=questions,
        )


def get_project_by_token(share_token: str) -> ProjectDetailOut | None:
    with get_connection() as conn:
        row = conn.execute(
            "SELECT id FROM projects WHERE share_token = ?", (share_token,)
        ).fetchone()
        if row is None:
            return None
        project_id = row["id"]
    return get_project(project_id)


def update_project(project_id: str, data: ProjectUpdate) -> ProjectDetailOut | None:
    existing = get_project(project_id)
    if existing is None:
        return None

    fields: dict[str, Any] = {}
    for key in (
        "name",
        "project_type",
        "client_name",
        "client_email",
        "client_company",
        "deadline",
        "budget",
        "client_request",
        "special_notes",
        "link_status",
    ):
        val = getattr(data, key)
        if val is not None:
            fields[key] = val.strip() if isinstance(val, str) else val

    if not fields:
        return existing

    fields["updated_at"] = _utc_now()
    assignments = ", ".join(f"{k} = ?" for k in fields)
    values = list(fields.values()) + [project_id]

    with get_connection() as conn:
        conn.execute(f"UPDATE projects SET {assignments} WHERE id = ?", values)
    return get_project(project_id)


def save_project_analysis(
    project_id: str,
    clarity_score: int,
    ai_summary: str,
    analysis: dict[str, Any],
    link_status: str | None = None,
) -> ProjectDetailOut | None:
    now = _utc_now()
    with get_connection() as conn:
        if link_status:
            conn.execute(
                """
                UPDATE projects
                SET clarity_score = ?, ai_summary = ?, analysis_json = ?,
                    link_status = ?, updated_at = ?
                WHERE id = ?
                """,
                (clarity_score, ai_summary, json.dumps(analysis), link_status, now, project_id),
            )
        else:
            conn.execute(
                """
                UPDATE projects
                SET clarity_score = ?, ai_summary = ?, analysis_json = ?, updated_at = ?
                WHERE id = ?
                """,
                (clarity_score, ai_summary, json.dumps(analysis), now, project_id),
            )
    return get_project(project_id)


def delete_project(project_id: str) -> bool:
    with get_connection() as conn:
        cur = conn.execute("DELETE FROM projects WHERE id = ?", (project_id,))
        return cur.rowcount > 0


def add_question(project_id: str, data: QuestionCreate) -> QuestionOut:
    now = _utc_now()
    q_id = str(uuid.uuid4())
    with get_connection() as conn:
        max_row = conn.execute(
            "SELECT COALESCE(MAX(order_index), -1) AS max_idx FROM questions WHERE project_id = ?",
            (project_id,),
        ).fetchone()
        next_idx = (max_row["max_idx"] if max_row else -1) + 1

        conn.execute(
            """
            INSERT INTO questions (
                id, project_id, question_text, question_type, options_json,
                is_required, image_url, image_caption, developer_note,
                ai_generated, order_index, created_at
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (
                q_id,
                project_id,
                data.question_text.strip(),
                data.question_type,
                json.dumps([o.strip() for o in data.options if o.strip()]),
                1 if data.is_required else 0,
                data.image_url.strip(),
                data.image_caption.strip(),
                data.developer_note.strip(),
                1 if data.ai_generated else 0,
                next_idx,
                now,
            ),
        )
        conn.execute("UPDATE projects SET updated_at = ? WHERE id = ?", (now, project_id))
        row = conn.execute("SELECT * FROM questions WHERE id = ?", (q_id,)).fetchone()
        assert row is not None
        return _row_to_question(row)


def replace_ai_questions(project_id: str, items: list[QuestionCreate]) -> list[QuestionOut]:
    now = _utc_now()
    with get_connection() as conn:
        conn.execute(
            "DELETE FROM questions WHERE project_id = ? AND ai_generated = 1 AND answered_at IS NULL",
            (project_id,),
        )
        max_row = conn.execute(
            "SELECT COALESCE(MAX(order_index), -1) AS max_idx FROM questions WHERE project_id = ?",
            (project_id,),
        ).fetchone()
        next_idx = (max_row["max_idx"] if max_row else -1) + 1

        created_ids: list[str] = []
        for idx, item in enumerate(items):
            q_id = str(uuid.uuid4())
            created_ids.append(q_id)
            conn.execute(
                """
                INSERT INTO questions (
                    id, project_id, question_text, question_type, options_json,
                    is_required, image_url, image_caption, developer_note,
                    ai_generated, order_index, created_at
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 1, ?, ?)
                """,
                (
                    q_id,
                    project_id,
                    item.question_text.strip(),
                    item.question_type,
                    json.dumps([o.strip() for o in item.options if o.strip()]),
                    1 if item.is_required else 0,
                    item.image_url.strip(),
                    item.image_caption.strip(),
                    item.developer_note.strip(),
                    next_idx + idx,
                    now,
                ),
            )
        conn.execute("UPDATE projects SET updated_at = ? WHERE id = ?", (now, project_id))
        rows = conn.execute(
            "SELECT * FROM questions WHERE project_id = ? ORDER BY order_index ASC, created_at ASC",
            (project_id,),
        ).fetchall()
        return [_row_to_question(r) for r in rows]


def update_question(
    project_id: str, question_id: str, data: QuestionUpdate
) -> QuestionOut | None:
    fields: dict[str, Any] = {}
    if data.question_text is not None:
        fields["question_text"] = data.question_text.strip()
    if data.question_type is not None:
        fields["question_type"] = data.question_type
    if data.options is not None:
        fields["options_json"] = json.dumps([o.strip() for o in data.options if o.strip()])
    if data.is_required is not None:
        fields["is_required"] = 1 if data.is_required else 0
    if data.image_url is not None:
        fields["image_url"] = data.image_url.strip()
    if data.image_caption is not None:
        fields["image_caption"] = data.image_caption.strip()
    if data.developer_note is not None:
        fields["developer_note"] = data.developer_note.strip()
    if data.order_index is not None:
        fields["order_index"] = data.order_index

    if not fields:
        with get_connection() as conn:
            row = conn.execute(
                "SELECT * FROM questions WHERE id = ? AND project_id = ?",
                (question_id, project_id),
            ).fetchone()
            return _row_to_question(row) if row else None

    assignments = ", ".join(f"{k} = ?" for k in fields)
    values = list(fields.values()) + [question_id, project_id]
    now = _utc_now()

    with get_connection() as conn:
        cur = conn.execute(
            f"UPDATE questions SET {assignments} WHERE id = ? AND project_id = ?",
            values,
        )
        if cur.rowcount == 0:
            return None
        conn.execute("UPDATE projects SET updated_at = ? WHERE id = ?", (now, project_id))
        row = conn.execute("SELECT * FROM questions WHERE id = ?", (question_id,)).fetchone()
        return _row_to_question(row) if row else None


def delete_question(project_id: str, question_id: str) -> bool:
    now = _utc_now()
    with get_connection() as conn:
        cur = conn.execute(
            "DELETE FROM questions WHERE id = ? AND project_id = ?",
            (question_id, project_id),
        )
        if cur.rowcount > 0:
            conn.execute("UPDATE projects SET updated_at = ? WHERE id = ?", (now, project_id))
            return True
        return False


def save_client_submission(project_id: str, answers: list[ClientAnswerItem]) -> ProjectDetailOut | None:
    now = _utc_now()
    with get_connection() as conn:
        for item in answers:
            agreed_int = None if item.agreed is None else (1 if item.agreed else 0)
            conn.execute(
                """
                UPDATE questions
                SET client_answer_json = ?, client_agreed = ?, client_comment = ?, answered_at = ?
                WHERE id = ? AND project_id = ?
                """,
                (
                    json.dumps(item.answer),
                    agreed_int,
                    item.comment.strip(),
                    now,
                    item.question_id,
                    project_id,
                ),
            )
        conn.execute(
            """
            UPDATE projects
            SET link_status = 'submitted', submitted_at = ?, updated_at = ?
            WHERE id = ?
            """,
            (now, now, project_id),
        )
    return get_project(project_id)


def _clean_str_list(values: list[str]) -> list[str]:
    return [v.strip() for v in values if isinstance(v, str) and v.strip()]


def update_project_brief(
    project_id: str, brief: BriefSectionsUpdate
) -> ProjectDetailOut | None:
    """Update editable brief_sections inside analysis_json without losing other analysis data."""
    existing = get_project(project_id)
    if existing is None:
        return None

    updated_analysis = dict(existing.analysis)
    updated_analysis["brief_sections"] = {
        "overview": brief.overview.strip(),
        "scope_included": _clean_str_list(brief.scope_included),
        "out_of_scope": _clean_str_list(brief.out_of_scope),
        "deliverables": _clean_str_list(brief.deliverables),
        "risks_and_assumptions": _clean_str_list(brief.risks_and_assumptions),
    }

    now = _utc_now()
    with get_connection() as conn:
        conn.execute(
            "UPDATE projects SET analysis_json = ?, updated_at = ? WHERE id = ?",
            (json.dumps(updated_analysis), now, project_id),
        )
    return get_project(project_id)


def update_project_milestones(
    project_id: str, milestones: list[MilestoneItem] | list[dict[str, Any]]
) -> ProjectDetailOut | None:
    """Persist implementation milestones inside analysis_json."""
    existing = get_project(project_id)
    if existing is None:
        return None

    normalized: list[dict[str, Any]] = []
    for item in milestones:
        data = item.model_dump() if isinstance(item, MilestoneItem) else dict(item)
        title = str(data.get("title") or "").strip()
        if not title:
            continue
        m_id = str(data.get("id") or "").strip() or f"ms_{uuid.uuid4().hex[:8]}"
        status_val = str(data.get("status") or "planned").strip()
        if status_val not in ("planned", "in_progress", "done"):
            status_val = "planned"
        raw_days = data.get("estimated_days", 1.0)
        try:
            est_days = max(0.25, min(365.0, float(raw_days)))
        except (TypeError, ValueError):
            est_days = 1.0
        tasks = _clean_str_list(list(data.get("tasks") or []))
        normalized.append(
            {
                "id": m_id,
                "title": title,
                "description": str(data.get("description") or "").strip(),
                "estimated_days": round(est_days, 2),
                "tasks": tasks,
                "status": status_val,
            }
        )

    updated_analysis = dict(existing.analysis)
    updated_analysis["milestones"] = normalized

    now = _utc_now()
    with get_connection() as conn:
        conn.execute(
            "UPDATE projects SET analysis_json = ?, updated_at = ? WHERE id = ?",
            (json.dumps(updated_analysis), now, project_id),
        )
    return get_project(project_id)


def reorder_questions(project_id: str, question_ids: list[str]) -> list[QuestionOut]:
    """Reorder project questions deterministically based on provided question_ids."""
    now = _utc_now()
    with get_connection() as conn:
        rows = conn.execute(
            "SELECT id FROM questions WHERE project_id = ? ORDER BY order_index ASC, created_at ASC",
            (project_id,),
        ).fetchall()
        existing_ids = [row["id"] for row in rows]
        if not existing_ids:
            return []

        existing_set = set(existing_ids)
        ordered: list[str] = []
        seen: set[str] = set()
        for qid in question_ids:
            if qid in existing_set and qid not in seen:
                ordered.append(qid)
                seen.add(qid)
        for qid in existing_ids:
            if qid not in seen:
                ordered.append(qid)

        for idx, qid in enumerate(ordered):
            conn.execute(
                "UPDATE questions SET order_index = ? WHERE id = ? AND project_id = ?",
                (idx, qid, project_id),
            )
        conn.execute("UPDATE projects SET updated_at = ? WHERE id = ?", (now, project_id))

        updated_rows = conn.execute(
            "SELECT * FROM questions WHERE project_id = ? ORDER BY order_index ASC, created_at ASC",
            (project_id,),
        ).fetchall()
        return [_row_to_question(r) for r in updated_rows]
