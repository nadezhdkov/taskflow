import uuid

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import get_current_user_id, get_db_session, get_editable_comment, get_editable_task, get_owned_task
from app.models.comment import Comment
from app.models.task import Task
from app.schemas.comment import CommentCreate, CommentRead, CommentUpdate
from app.services import comment_service

router = APIRouter(tags=["comments"])


@router.get("/tasks/{task_id}/comments", response_model=list[CommentRead])
async def list_comments(
    task: Task = Depends(get_owned_task),
    db: AsyncSession = Depends(get_db_session),
) -> list[Comment]:
    return await comment_service.list_comments(db, task.id)


@router.post("/tasks/{task_id}/comments", response_model=CommentRead, status_code=201)
async def create_comment(
    payload: CommentCreate,
    task: Task = Depends(get_editable_task),
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
) -> Comment:
    return await comment_service.create_comment(db, task.id, user_id, payload)


@router.patch("/comments/{comment_id}", response_model=CommentRead)
async def update_comment(
    payload: CommentUpdate,
    comment: Comment = Depends(get_editable_comment),
    db: AsyncSession = Depends(get_db_session),
) -> Comment:
    return await comment_service.update_comment(db, comment, payload)


@router.delete("/comments/{comment_id}", status_code=204)
async def delete_comment(
    comment: Comment = Depends(get_editable_comment),
    db: AsyncSession = Depends(get_db_session),
) -> None:
    await comment_service.delete_comment(db, comment)
