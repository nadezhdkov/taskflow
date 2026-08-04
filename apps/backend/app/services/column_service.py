import uuid

from sqlalchemy.ext.asyncio import AsyncSession

from app.models.column import Column
from app.repositories import column_repository
from app.schemas.column import ColumnCreate, ColumnUpdate


async def list_columns(db: AsyncSession, board_id: uuid.UUID) -> list[Column]:
    return await column_repository.list_by_board(db, board_id)


async def get_column(db: AsyncSession, column_id: uuid.UUID) -> Column | None:
    return await column_repository.get_by_id(db, column_id)


async def create_column(db: AsyncSession, board_id: uuid.UUID, payload: ColumnCreate) -> Column:
    position = payload.position
    if position is None:
        position = await column_repository.max_position(db, board_id) + 1.0
    column = Column(board_id=board_id, name=payload.name, position=position)
    return await column_repository.create(db, column)


async def update_column(db: AsyncSession, column: Column, payload: ColumnUpdate) -> Column:
    return await column_repository.update(db, column, name=payload.name, position=payload.position)


async def delete_column(db: AsyncSession, column: Column) -> None:
    await column_repository.delete(db, column)
