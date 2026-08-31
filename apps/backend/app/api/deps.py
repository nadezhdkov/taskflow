import uuid
from collections.abc import AsyncGenerator

from fastapi import Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.core.db import get_db
from app.models.board import Board
from app.models.checklist import Checklist, ChecklistItem
from app.models.column import Column
from app.models.comment import Comment
from app.models.label import Label
from app.models.task import Task
from app.services import board_service, checklist_service, column_service, comment_service, label_service, task_service


async def get_db_session() -> AsyncGenerator[AsyncSession, None]:
    async for session in get_db():
        yield session


def get_current_user_id() -> uuid.UUID:
    # Único usuário local — nenhuma identidade derivada da requisição.
    return get_settings().default_user_id


async def get_owned_board(board_id: uuid.UUID, db: AsyncSession = Depends(get_db_session)) -> Board:
    board = await board_service.get_board(db, board_id)
    if board is None:
        raise HTTPException(status_code=404, detail="Board not found")
    return board


# get_editable_board / get_board_as_owner: com um único usuário dono de tudo, a
# checagem de posse é sempre a mesma checagem de existência — mantidos como
# aliases para não precisar renomear os call sites em boards.py.
get_editable_board = get_owned_board
get_board_as_owner = get_owned_board


async def get_editable_column(column_id: uuid.UUID, db: AsyncSession = Depends(get_db_session)) -> Column:
    column = await column_service.get_column(db, column_id)
    if column is None:
        raise HTTPException(status_code=404, detail="Column not found")
    return column


async def _resolve_task(db: AsyncSession, task_id: uuid.UUID) -> Task:
    task = await task_service.get_task(db, task_id)
    if task is None:
        raise HTTPException(status_code=404, detail="Task not found")
    return task


async def get_owned_task(task_id: uuid.UUID, db: AsyncSession = Depends(get_db_session)) -> Task:
    return await _resolve_task(db, task_id)


get_editable_task = get_owned_task


async def get_editable_label(label_id: uuid.UUID, db: AsyncSession = Depends(get_db_session)) -> Label:
    label = await label_service.get_label(db, label_id)
    if label is None:
        raise HTTPException(status_code=404, detail="Label not found")
    return label


async def get_editable_checklist(checklist_id: uuid.UUID, db: AsyncSession = Depends(get_db_session)) -> Checklist:
    checklist = await checklist_service.get_checklist(db, checklist_id)
    if checklist is None:
        raise HTTPException(status_code=404, detail="Checklist not found")
    return checklist


async def get_editable_checklist_item(item_id: uuid.UUID, db: AsyncSession = Depends(get_db_session)) -> ChecklistItem:
    item = await checklist_service.get_item(db, item_id)
    if item is None:
        raise HTTPException(status_code=404, detail="Checklist item not found")
    return item


async def get_editable_comment(comment_id: uuid.UUID, db: AsyncSession = Depends(get_db_session)) -> Comment:
    comment = await comment_service.get_comment(db, comment_id)
    if comment is None:
        raise HTTPException(status_code=404, detail="Comment not found")
    return comment
