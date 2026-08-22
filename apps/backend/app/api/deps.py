import uuid
from collections.abc import AsyncGenerator

from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from jwt import InvalidTokenError
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.db import get_db
from app.core.security import decode_access_token
from app.models.board import Board
from app.models.board_member import BoardRole
from app.models.checklist import Checklist, ChecklistItem
from app.models.column import Column
from app.models.comment import Comment
from app.models.label import Label
from app.models.task import Task
from app.services import (
    board_member_service,
    board_service,
    checklist_service,
    column_service,
    comment_service,
    label_service,
    task_service,
)

_bearer_scheme = HTTPBearer()

_ROLE_RANK = {BoardRole.viewer: 0, BoardRole.editor: 1, BoardRole.owner: 2}


async def get_db_session() -> AsyncGenerator[AsyncSession, None]:
    async for session in get_db():
        yield session


def get_current_user_id(
    credentials: HTTPAuthorizationCredentials = Depends(_bearer_scheme),
) -> uuid.UUID:
    try:
        payload = decode_access_token(credentials.credentials)
        return uuid.UUID(payload["sub"])
    except (InvalidTokenError, KeyError, ValueError) as exc:
        raise HTTPException(status_code=401, detail="Não autenticado") from exc


async def _require_board_role(db: AsyncSession, board_id: uuid.UUID, user_id: uuid.UUID, min_role: BoardRole) -> Board:
    board = await board_service.get_board(db, board_id)
    member = await board_member_service.get_membership(db, board_id, user_id) if board is not None else None
    if board is None or member is None or _ROLE_RANK[member.role] < _ROLE_RANK[min_role]:
        # 404, não 403: não revela a quem não tem acesso se o recurso existe.
        raise HTTPException(status_code=404, detail="Board not found")
    return board


async def get_owned_board(
    board_id: uuid.UUID,
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
) -> Board:
    return await _require_board_role(db, board_id, user_id, BoardRole.viewer)


async def get_editable_board(
    board_id: uuid.UUID,
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
) -> Board:
    return await _require_board_role(db, board_id, user_id, BoardRole.editor)


async def get_board_as_owner(
    board_id: uuid.UUID,
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
) -> Board:
    return await _require_board_role(db, board_id, user_id, BoardRole.owner)


async def _resolve_column(db: AsyncSession, column_id: uuid.UUID) -> Column:
    column = await column_service.get_column(db, column_id)
    if column is None:
        raise HTTPException(status_code=404, detail="Column not found")
    return column


async def get_editable_column(
    column_id: uuid.UUID,
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
) -> Column:
    column = await _resolve_column(db, column_id)
    try:
        await _require_board_role(db, column.board_id, user_id, BoardRole.editor)
    except HTTPException:
        raise HTTPException(status_code=404, detail="Column not found") from None
    return column


async def _resolve_task(db: AsyncSession, task_id: uuid.UUID) -> Task:
    task = await task_service.get_task(db, task_id)
    if task is None:
        raise HTTPException(status_code=404, detail="Task not found")
    return task


async def get_owned_task(
    task_id: uuid.UUID,
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
) -> Task:
    task = await _resolve_task(db, task_id)
    try:
        await _require_board_role(db, task.board_id, user_id, BoardRole.viewer)
    except HTTPException:
        raise HTTPException(status_code=404, detail="Task not found") from None
    return task


async def get_editable_task(
    task_id: uuid.UUID,
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
) -> Task:
    task = await _resolve_task(db, task_id)
    try:
        await _require_board_role(db, task.board_id, user_id, BoardRole.editor)
    except HTTPException:
        raise HTTPException(status_code=404, detail="Task not found") from None
    return task


async def get_editable_label(
    label_id: uuid.UUID,
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
) -> Label:
    label = await label_service.get_label(db, label_id)
    if label is None:
        raise HTTPException(status_code=404, detail="Label not found")
    try:
        await _require_board_role(db, label.board_id, user_id, BoardRole.editor)
    except HTTPException:
        raise HTTPException(status_code=404, detail="Label not found") from None
    return label


async def get_editable_checklist(
    checklist_id: uuid.UUID,
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
) -> Checklist:
    checklist = await checklist_service.get_checklist(db, checklist_id)
    if checklist is None:
        raise HTTPException(status_code=404, detail="Checklist not found")
    task = await _resolve_task(db, checklist.task_id)
    try:
        await _require_board_role(db, task.board_id, user_id, BoardRole.editor)
    except HTTPException:
        raise HTTPException(status_code=404, detail="Checklist not found") from None
    return checklist


async def get_editable_checklist_item(
    item_id: uuid.UUID,
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
) -> ChecklistItem:
    item = await checklist_service.get_item(db, item_id)
    if item is None:
        raise HTTPException(status_code=404, detail="Checklist item not found")
    checklist = await checklist_service.get_checklist(db, item.checklist_id)
    if checklist is None:
        raise HTTPException(status_code=404, detail="Checklist item not found")
    task = await _resolve_task(db, checklist.task_id)
    try:
        await _require_board_role(db, task.board_id, user_id, BoardRole.editor)
    except HTTPException:
        raise HTTPException(status_code=404, detail="Checklist item not found") from None
    return item


async def get_editable_comment(
    comment_id: uuid.UUID,
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
) -> Comment:
    comment = await comment_service.get_comment(db, comment_id)
    if comment is None:
        raise HTTPException(status_code=404, detail="Comment not found")
    task = await _resolve_task(db, comment.task_id)
    try:
        await _require_board_role(db, task.board_id, user_id, BoardRole.editor)
    except HTTPException:
        raise HTTPException(status_code=404, detail="Comment not found") from None
    # Papel editor+ dá direito de comentar, mas só o autor pode editar/excluir
    # o próprio comentário — sem poder de moderação do owner nesta leva.
    if comment.author_id != user_id:
        raise HTTPException(status_code=403, detail="Só o autor pode editar ou excluir este comentário")
    return comment
