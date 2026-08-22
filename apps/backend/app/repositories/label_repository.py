import uuid

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.label import Label


async def get_by_id(db: AsyncSession, label_id: uuid.UUID) -> Label | None:
    return await db.get(Label, label_id)


async def list_by_board(db: AsyncSession, board_id: uuid.UUID) -> list[Label]:
    result = await db.execute(select(Label).where(Label.board_id == board_id).order_by(Label.created_at))
    return list(result.scalars().all())


async def list_by_ids(db: AsyncSession, board_id: uuid.UUID, label_ids: list[uuid.UUID]) -> list[Label]:
    if not label_ids:
        return []
    result = await db.execute(
        select(Label).where(Label.board_id == board_id, Label.id.in_(label_ids))
    )
    return list(result.scalars().all())


async def create(db: AsyncSession, label: Label) -> Label:
    db.add(label)
    await db.commit()
    await db.refresh(label)
    return label


async def update(db: AsyncSession, label: Label, **fields: object) -> Label:
    for key, value in fields.items():
        if value is not None:
            setattr(label, key, value)
    await db.commit()
    await db.refresh(label)
    return label


async def delete(db: AsyncSession, label: Label) -> None:
    await db.delete(label)
    await db.commit()
