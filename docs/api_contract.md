# BriefReady API Contract (v1)

Base path: `/api/v1`

## 1. Root
`GET /`

Response `200 OK`:
```json
{
  "message": "BriefReady API is running",
  "docs": "/docs"
}
```

## 2. Health Check
`GET /api/v1/health`

Response `200 OK`:
```json
{
  "success": true,
  "service": "BriefReady API",
  "status": "healthy"
}
```

## 3. Project Templates / Categories
`GET /api/v1/templates`

Response `200 OK`:
```json
{
  "categories": [
    {
      "id": "website",
      "name": "Website Development",
      "description": "Marketing sites, e-commerce stores, landing pages, and web applications.",
      "checklist_items": ["Target audience and primary conversion goal", "..."]
    }
  ]
}
```

## 4. Analyze Client Message
`POST /api/v1/analyze`

Request body:
```json
{
  "text": "I need a modern e-commerce website for my clothing brand. It should have product pages and payment functionality. Finish it ASAP.",
  "project_type": "website"
}
```
- `text` (string, required): 20–12,000 characters after trimming.
- `project_type` (`ProjectType | null`, optional): One of `generic`, `website`, `mobile_app`, `ui_ux`, `graphic_design`, `video_editing`. If `null`, BriefReady classifies automatically.

Response `200 OK`:
```json
{
  "analysis_id": "analysis_001",
  "project_type": "website",
  "status": "completed",
  "requirements": [
    {
      "id": "req_001",
      "title": "Product pages",
      "description": "The website should include product pages.",
      "status": "confirmed",
      "evidence": {
        "quote": "product pages",
        "start": 88,
        "end": 101
      }
    }
  ],
  "question_groups": [
    {
      "category": "project_scope",
      "title": "Project Scope",
      "questions": [
        {
          "id": "q_001",
          "text": "How many products should the website initially support?",
          "category": "project_scope",
          "linked_requirement_ids": ["req_003"],
          "priority": "high",
          "priority_score": 8.5,
          "priority_reason": "Product quantity affects project scope."
        }
      ]
    }
  ],
  "brief": {
    "overview": "An e-commerce website for a clothing brand.",
    "confirmed_scope": ["Product pages", "Payment functionality"],
    "deliverables": ["E-commerce website"],
    "timeline": "To be confirmed",
    "client_responsibilities": [],
    "unresolved_items": ["Visual design direction", "Initial product quantity", "Launch date"]
  },
  "metadata": {
    "provider": "gemini",
    "model": "gemini-2.5-flash",
    "processing_time_ms": 3200,
    "degraded": false
  }
}
```

## 5. Project Workspace Extensions

- `PATCH /api/v1/projects/{project_id}/brief` — Update editable brief sections (`overview`, `scope_included`, `out_of_scope`, `deliverables`, `risks_and_assumptions`) while preserving extracted requirements and milestones.
- `GET /api/v1/projects/{project_id}/export` — Export a complete client-ready Markdown brief (`filename`, `markdown`) including metadata, requirements, brief sections, implementation roadmap, and client clarifications.
- `POST /api/v1/projects/{project_id}/questions/reorder` — Reorder client form questions deterministically using `{"question_ids": ["..."]}`.
- `POST /api/v1/projects/{project_id}/milestones/generate` — Generate a phased AI implementation roadmap with estimated days and tasks (with deterministic fallback when no provider key is configured).
- `PATCH /api/v1/projects/{project_id}/milestones` — Save edited milestones or update milestone status (`planned` | `in_progress` | `done`).
