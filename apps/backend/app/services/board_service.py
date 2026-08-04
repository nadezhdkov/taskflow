import uuid

from sqlalchemy.ext.asyncio import AsyncSession

from app.models.board import Board
from app.repositories import board_repository
from app.schemas.board import BoardCreate, BoardUpdate


async def list_boards(db: AsyncSession, owner_id: uuid.UUID) -> list[Board]:
    return await board_repository.list_by_owner(db, owner_id)


async def get_board(db: AsyncSession, board_id: uuid.UUID) -> Board | None:
    return await board_repository.get_by_id(db, board_id)


async def create_board(db: AsyncSession, owner_id: uuid.UUID, payload: BoardCreate) -> Board:
    board = Board(name=payload.name, description=payload.description, owner_id=owner_id)
    return await board_repository.create(db, board)


async def update_board(db: AsyncSession, board: Board, payload: BoardUpdate) -> Board:
    return await board_repository.update(db, board, name=payload.name, description=payload.description)


async def delete_board(db: AsyncSession, board: Board) -> None:
    await board_repository.delete(db, board)
