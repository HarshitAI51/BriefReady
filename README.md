# BriefReady

AI-powered client requirement analysis: convert unstructured client messages into evidence-grounded requirements, prioritized clarification questions, and a deterministic, editable project brief.

## Architecture
- **Backend (`backend/`)**: FastAPI modular monolith with Python preprocessing, Gemini primary + Groq fallback extraction, deterministic evidence verification, question clustering/prioritization, and deterministic brief generation.
- **Frontend (`frontend/`)**: Flutter Web (Riverpod + GoRouter) — to be scaffolded next.
- **Docs (`docs/`)**: API contract and architecture documentation.

## Quickstart (Backend)
```bash
cd backend
python -m venv .venv
# Windows PowerShell: .venv\Scripts\Activate.ps1
pip install -r requirements.txt
copy .env.example .env
uvicorn app.main:app --reload
```

Run tests:
```bash
cd backend
pytest
```
