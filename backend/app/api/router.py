from fastapi import APIRouter

from app.api.v1 import analyze, health, templates

api_router = APIRouter(prefix="/api/v1")
api_router.include_router(health.router, tags=["health"])
api_router.include_router(templates.router, tags=["templates"])
api_router.include_router(analyze.router, tags=["analyze"])
