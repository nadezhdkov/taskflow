import uuid
from pathlib import Path

from fastapi import HTTPException, UploadFile
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.models.board import Board
from app.models.task import Task
from app.repositories import board_repository, task_repository

settings = get_settings()

ALLOWED_CONTENT_TYPES = {
    "image/png": ".png",
    "image/jpeg": ".jpg",
    "image/webp": ".webp",
}


def _delete_existing_file(banner_image_url: str | None) -> None:
    if not banner_image_url:
        return
    filename = banner_image_url.rsplit("/", 1)[-1]
    existing = settings.uploads_path / filename
    if existing.is_file():
        existing.unlink(missing_ok=True)


async def upload_banner(db: AsyncSession, task: Task, file: UploadFile) -> Task:
    if file.content_type not in ALLOWED_CONTENT_TYPES:
        raise HTTPException(status_code=415, detail="Unsupported image type")

    contents = await file.read()
    if len(contents) > settings.max_upload_size_bytes:
        raise HTTPException(status_code=413, detail="File too large")

    _delete_existing_file(task.banner_image_url)

    extension = ALLOWED_CONTENT_TYPES[file.content_type]
    filename = f"{uuid.uuid4()}{extension}"
    destination = settings.uploads_path / filename
    destination.write_bytes(contents)

    return await task_repository.update(db, task, banner_image_url=f"/uploads/{filename}")


async def remove_banner(db: AsyncSession, task: Task) -> Task:
    _delete_existing_file(task.banner_image_url)
    task.banner_image_url = None
    await db.commit()
    await db.refresh(task)
    return task


async def upload_board_image(db: AsyncSession, board: Board, file: UploadFile) -> Board:
    if file.content_type not in ALLOWED_CONTENT_TYPES:
        raise HTTPException(status_code=415, detail="Unsupported image type")

    contents = await file.read()
    if len(contents) > settings.max_upload_size_bytes:
        raise HTTPException(status_code=413, detail="File too large")

    _delete_existing_file(board.image_url)

    extension = ALLOWED_CONTENT_TYPES[file.content_type]
    filename = f"{uuid.uuid4()}{extension}"
    destination = settings.uploads_path / filename
    destination.write_bytes(contents)

    return await board_repository.update(db, board, image_url=f"/uploads/{filename}")


async def remove_board_image(db: AsyncSession, board: Board) -> Board:
    _delete_existing_file(board.image_url)
    board.image_url = None
    await db.commit()
    await db.refresh(board)
    return board
