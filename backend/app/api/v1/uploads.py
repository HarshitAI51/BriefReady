import base64
import uuid
from pathlib import Path

from fastapi import APIRouter, File, HTTPException, UploadFile, status
from pydantic import BaseModel, Field

router = APIRouter(prefix="/uploads")

UPLOAD_DIR = Path(__file__).resolve().parents[3] / "uploads"
ALLOWED_EXTENSIONS = {".png", ".jpg", ".jpeg", ".webp", ".gif"}
MAX_IMAGE_BYTES = 5 * 1024 * 1024  # 5 MB


class Base64ImageUpload(BaseModel):
    filename: str = Field(default="reference.png", max_length=255)
    data_base64: str = Field(..., min_length=10)


@router.post("/image")
async def upload_image(file: UploadFile = File(...)) -> dict[str, str]:
    ext = Path(file.filename or "image.png").suffix.lower()
    if ext not in ALLOWED_EXTENSIONS:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Unsupported image format. Use PNG, JPG, WEBP, or GIF.",
        )

    content = await file.read()
    if len(content) > MAX_IMAGE_BYTES:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Image exceeds 5 MB limit.",
        )

    UPLOAD_DIR.mkdir(parents=True, exist_ok=True)
    saved_name = f"{uuid.uuid4().hex}{ext}"
    (UPLOAD_DIR / saved_name).write_bytes(content)
    return {"url": f"/uploads/{saved_name}", "filename": saved_name}


@router.post("/image-base64")
async def upload_image_base64(payload: Base64ImageUpload) -> dict[str, str]:
    raw = payload.data_base64.strip()
    if "," in raw and raw.startswith("data:"):
        raw = raw.split(",", 1)[1]

    try:
        content = base64.b64decode(raw, validate=True)
    except Exception as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid base64 image payload.",
        ) from exc

    if len(content) > MAX_IMAGE_BYTES:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Image exceeds 5 MB limit.",
        )

    ext = Path(payload.filename).suffix.lower()
    if ext not in ALLOWED_EXTENSIONS:
        ext = ".png"

    UPLOAD_DIR.mkdir(parents=True, exist_ok=True)
    saved_name = f"{uuid.uuid4().hex}{ext}"
    (UPLOAD_DIR / saved_name).write_bytes(content)
    return {"url": f"/uploads/{saved_name}", "filename": saved_name}
