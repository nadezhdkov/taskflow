import uuid

from sqlalchemy.ext.asyncio import AsyncSession

from app.models.comment import Comment
from app.repositories import comment_repository
from app.schemas.comment import CommentCreate, CommentUpdate


async def list_comments(db: AsyncSession, task_id: uuid.UUID) -> list[Comment]:
    return await comment_repository.list_by_task(db, task_id)


async def get_comment(db: AsyncSession, comment_id: uuid.UUID) -> Comment | None:
    return await comment_repository.get_by_id(db, comment_id)


async def create_comment(
    db: AsyncSession, task_id: uuid.UUID, author_id: uuid.UUID, payload: CommentCreate
) -> Comment:
    comment = Comment(task_id=task_id, author_id=author_id, body=payload.body)
    return await comment_repository.create(db, comment)


async def update_comment(db: AsyncSession, comment: Comment, payload: CommentUpdate) -> Comment:
    return await comment_repository.update(db, comment, payload.body)


async def delete_comment(db: AsyncSession, comment: Comment) -> None:
    await comment_repository.delete(db, comment)
