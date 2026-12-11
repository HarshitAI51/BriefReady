from fastapi import APIRouter

from app.api.v1 import analyze, client_forms, health, projects, templates, uploads

api_router = APIRouter(prefix="/api/v1")
api_router.include_router(health.router, tags=["health"])
api_router.include_router(templates.router, tags=["templates"])
api_router.include_router(analyze.router, tags=["analyze"])
api_router.include_router(projects.router, tags=["projects"])
api_router.include_router(client_forms.router, tags=["client-forms"])
api_router.include_router(uploads.router, tags=["uploads"])
