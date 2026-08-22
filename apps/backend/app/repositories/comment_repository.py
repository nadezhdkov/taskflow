import uuid

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.comment import Comment


async def get_by_id(db: AsyncSession, comment_id: uuid.UUID) -> Comment | None:
    return await db.get(Comment, comment_id)


async def list_by_task(db: AsyncSession, task_id: uuid.UUID) -> list[Comment]:
    result = await db.execute(select(Comment).where(Comment.task_id == task_id).order_by(Comment.created_at))
    return list(result.scalars().all())


async def create(db: AsyncSession, comment: Comment) -> Comment:
    db.add(comment)
    await db.commit()
    await db.refresh(comment)
    return comment


async def update(db: AsyncSession, comment: Comment, body: str) -> Comment:
    comment.body = body
    await db.commit()
    await db.refresh(comment)
    return comment


async def delete(db: AsyncSession, comment: Comment) -> None:
    await db.delete(comment)
    await db.commit()
