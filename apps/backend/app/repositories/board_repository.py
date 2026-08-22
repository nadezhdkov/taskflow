import uuid

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.board import Board
from app.models.board_member import BoardMember


async def get_by_id(db: AsyncSession, board_id: uuid.UUID) -> Board | None:
    return await db.get(Board, board_id)


async def list_for_member(db: AsyncSession, user_id: uuid.UUID) -> list[Board]:
    result = await db.execute(
        select(Board)
        .join(BoardMember, BoardMember.board_id == Board.id)
        .where(BoardMember.user_id == user_id)
        .order_by(Board.created_at)
    )
    return list(result.scalars().all())


async def create(db: AsyncSession, board: Board) -> Board:
    db.add(board)
    await db.commit()
    await db.refresh(board)
    return board


async def update(db: AsyncSession, board: Board, **fields: object) -> Board:
    for key, value in fields.items():
        if value is not None:
            setattr(board, key, value)
    await db.commit()
    await db.refresh(board)
    return board


async def delete(db: AsyncSession, board: Board) -> None:
    await db.delete(board)
    await db.commit()
