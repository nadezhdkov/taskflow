from fastapi import APIRouter, Depends, File, UploadFile
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import get_board_as_owner, get_db_session, get_editable_task
from app.models.board import Board
from app.models.task import Task
from app.schemas.board import BoardRead
from app.schemas.task import TaskRead
from app.services import upload_service

router = APIRouter(tags=["uploads"])


@router.post("/tasks/{task_id}/banner", response_model=TaskRead)
async def upload_banner(
    task: Task = Depends(get_editable_task),
    db: AsyncSession = Depends(get_db_session),
    file: UploadFile = File(...),
) -> Task:
    return await upload_service.upload_banner(db, task, file)


@router.delete("/tasks/{task_id}/banner", response_model=TaskRead)
async def delete_banner(
    task: Task = Depends(get_editable_task),
    db: AsyncSession = Depends(get_db_session),
) -> Task:
    return await upload_service.remove_banner(db, task)


@router.post("/boards/{board_id}/image", response_model=BoardRead)
async def upload_board_image(
    board: Board = Depends(get_board_as_owner),
    db: AsyncSession = Depends(get_db_session),
    file: UploadFile = File(...),
) -> Board:
    return await upload_service.upload_board_image(db, board, file)


@router.delete("/boards/{board_id}/image", response_model=BoardRead)
async def delete_board_image(
    board: Board = Depends(get_board_as_owner),
    db: AsyncSession = Depends(get_db_session),
) -> Board:
    return await upload_service.remove_board_image(db, board)
