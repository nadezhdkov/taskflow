import uuid

from fastapi import HTTPException
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.board import Board
from app.repositories import board_repository
from app.schemas.board import BoardCreate, BoardUpdate


async def list_boards(db: AsyncSession, user_id: uuid.UUID, parent_board_id: uuid.UUID | None) -> list[Board]:
    return await board_repository.list_for_owner(db, user_id, parent_board_id)


async def get_board(db: AsyncSession, board_id: uuid.UUID) -> Board | None:
    return await board_repository.get_by_id(db, board_id)


async def create_board(db: AsyncSession, owner_id: uuid.UUID, payload: BoardCreate) -> Board:
    if payload.parent_board_id is not None:
        parent = await board_repository.get_by_id(db, payload.parent_board_id)
        if parent is None or parent.owner_id != owner_id:
            raise HTTPException(status_code=404, detail="Board pai não encontrado")

    board = Board(
        name=payload.name,
        description=payload.description,
        owner_id=owner_id,
        parent_board_id=payload.parent_board_id,
        color=payload.color,
    )
    return await board_repository.create(db, board)


async def update_board(db: AsyncSession, board: Board, payload: BoardUpdate) -> Board:
    return await board_repository.update(
        db, board, name=payload.name, description=payload.description, color=payload.color
    )


async def delete_board(db: AsyncSession, board: Board) -> None:
    await board_repository.delete(db, board)
