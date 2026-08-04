import uuid
from collections.abc import AsyncGenerator

from fastapi import Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.core.db import get_db
from app.models.board import Board
from app.models.column import Column
from app.models.task import Task
from app.services import board_service, column_service, task_service

settings = get_settings()


async def get_db_session() -> AsyncGenerator[AsyncSession, None]:
    async for session in get_db():
        yield session


def get_current_user_id() -> uuid.UUID:
    # MVP stand-in: authentication ships in v0.2. A single seeded user owns
    # every resource for now; this is the only place that will change when
    # the JWT-backed dependency replaces it.
    return settings.default_user_id


async def get_owned_board(
    board_id: uuid.UUID,
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
) -> Board:
    board = await board_service.get_board(db, board_id)
    if board is None or board.owner_id != user_id:
        # 404, not 403: don't reveal whether the resource exists to a
        # non-owner.
        raise HTTPException(status_code=404, detail="Board not found")
    return board


async def get_owned_column(
    column_id: uuid.UUID,
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
) -> Column:
    column = await column_service.get_column(db, column_id)
    if column is None:
        raise HTTPException(status_code=404, detail="Column not found")
    board = await board_service.get_board(db, column.board_id)
    if board is None or board.owner_id != user_id:
        raise HTTPException(status_code=404, detail="Column not found")
    return column


async def get_owned_task(
    task_id: uuid.UUID,
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
) -> Task:
    task = await task_service.get_task(db, task_id)
    if task is None or task.user_id != user_id:
        raise HTTPException(status_code=404, detail="Task not found")
    return task
