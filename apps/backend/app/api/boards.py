import uuid

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import get_board_as_owner, get_current_user_id, get_db_session, get_owned_board
from app.core.ws_manager import broadcast_board_event
from app.models.board import Board
from app.schemas.board import BoardCreate, BoardRead, BoardUpdate
from app.services import board_service

router = APIRouter(tags=["boards"])


@router.get("/boards", response_model=list[BoardRead])
async def list_boards(
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
) -> list[Board]:
    return await board_service.list_boards(db, user_id)


@router.post("/boards", response_model=BoardRead, status_code=201)
async def create_board(
    payload: BoardCreate,
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
) -> Board:
    return await board_service.create_board(db, user_id, payload)


@router.get("/boards/{board_id}", response_model=BoardRead)
async def get_board(board: Board = Depends(get_owned_board)) -> Board:
    return board


@router.patch("/boards/{board_id}", response_model=BoardRead)
async def update_board(
    payload: BoardUpdate,
    board: Board = Depends(get_board_as_owner),
    db: AsyncSession = Depends(get_db_session),
) -> Board:
    board = await board_service.update_board(db, board, payload)
    await broadcast_board_event(board.id, "board.updated", BoardRead.model_validate(board).model_dump(mode="json"))
    return board


@router.delete("/boards/{board_id}", status_code=204)
async def delete_board(
    board: Board = Depends(get_board_as_owner),
    db: AsyncSession = Depends(get_db_session),
) -> None:
    await board_service.delete_board(db, board)
