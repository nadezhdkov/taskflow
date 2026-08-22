import uuid

from sqlalchemy.ext.asyncio import AsyncSession

from app.models.board import Board
from app.models.board_member import BoardMember, BoardRole
from app.repositories import board_member_repository, board_repository
from app.schemas.board import BoardCreate, BoardUpdate


async def list_boards(db: AsyncSession, user_id: uuid.UUID) -> list[Board]:
    return await board_repository.list_for_member(db, user_id)


async def get_board(db: AsyncSession, board_id: uuid.UUID) -> Board | None:
    return await board_repository.get_by_id(db, board_id)


async def create_board(db: AsyncSession, owner_id: uuid.UUID, payload: BoardCreate) -> Board:
    board = Board(name=payload.name, description=payload.description, owner_id=owner_id)
    board = await board_repository.create(db, board)
    await board_member_repository.create(
        db, BoardMember(board_id=board.id, user_id=owner_id, role=BoardRole.owner)
    )
    return board


async def update_board(db: AsyncSession, board: Board, payload: BoardUpdate) -> Board:
    return await board_repository.update(db, board, name=payload.name, description=payload.description)


async def delete_board(db: AsyncSession, board: Board) -> None:
    await board_repository.delete(db, board)
