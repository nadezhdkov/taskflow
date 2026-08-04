import uuid

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.column import Column


async def get_by_id(db: AsyncSession, column_id: uuid.UUID) -> Column | None:
    return await db.get(Column, column_id)


async def list_by_board(db: AsyncSession, board_id: uuid.UUID) -> list[Column]:
    result = await db.execute(select(Column).where(Column.board_id == board_id).order_by(Column.position))
    return list(result.scalars().all())


async def max_position(db: AsyncSession, board_id: uuid.UUID) -> float:
    result = await db.execute(select(func.max(Column.position)).where(Column.board_id == board_id))
    return result.scalar() or 0.0


async def create(db: AsyncSession, column: Column) -> Column:
    db.add(column)
    await db.commit()
    await db.refresh(column)
    return column


async def update(db: AsyncSession, column: Column, **fields: object) -> Column:
    for key, value in fields.items():
        if value is not None:
            setattr(column, key, value)
    await db.commit()
    await db.refresh(column)
    return column


async def delete(db: AsyncSession, column: Column) -> None:
    await db.delete(column)
    await db.commit()
