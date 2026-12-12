from pathlib import Path

from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from fastapi.staticfiles import StaticFiles

from app.api.router import api_router
from app.config import get_settings
from app.db.database import init_db
from app.logging.logger import configure_logging
from app.utils.exceptions import BriefReadyError


def create_app() -> FastAPI:
    settings = get_settings()
    configure_logging(settings.log_level)
    init_db()

    uploads_dir = Path(__file__).resolve().parents[1] / "uploads"
    uploads_dir.mkdir(parents=True, exist_ok=True)

    app = FastAPI(
        title="BriefReady API",
        version="2.0.0",
        description="AI-powered client requirements analysis & project collaboration platform",
    )

    
    app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "https://sparkly-seahorse-fc4ff8.netlify.app",
        "http://localhost:56058",
        "http://localhost:3000",
    ],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)


    @app.exception_handler(BriefReadyError)
    async def handle_briefready_error(_: Request, exc: BriefReadyError) -> JSONResponse:
        return JSONResponse(status_code=exc.status_code, content={"detail": exc.message})

    @app.get("/")
    async def root() -> dict[str, str]:
        return {
            "message": "BriefReady API is running",
            "docs": "/docs",
        }

    app.mount("/uploads", StaticFiles(directory=str(uploads_dir)), name="uploads")
    app.include_router(api_router)
    return app


app = create_app()
