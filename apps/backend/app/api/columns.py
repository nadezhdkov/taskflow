from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import get_db_session, get_editable_board, get_editable_column, get_owned_board
from app.core.ws_manager import broadcast_board_event
from app.models.board import Board
from app.models.column import Column
from app.schemas.column import ColumnCreate, ColumnRead, ColumnUpdate
from app.services import column_service

router = APIRouter(tags=["columns"])


@router.get("/boards/{board_id}/columns", response_model=list[ColumnRead])
async def list_columns(
    board: Board = Depends(get_owned_board),
    db: AsyncSession = Depends(get_db_session),
) -> list[Column]:
    return await column_service.list_columns(db, board.id)


@router.post("/boards/{board_id}/columns", response_model=ColumnRead, status_code=201)
async def create_column(
    payload: ColumnCreate,
    board: Board = Depends(get_editable_board),
    db: AsyncSession = Depends(get_db_session),
) -> Column:
    column = await column_service.create_column(db, board.id, payload)
    await broadcast_board_event(board.id, "column.created", ColumnRead.model_validate(column).model_dump(mode="json"))
    return column


@router.patch("/columns/{column_id}", response_model=ColumnRead)
async def update_column(
    payload: ColumnUpdate,
    column: Column = Depends(get_editable_column),
    db: AsyncSession = Depends(get_db_session),
) -> Column:
    column = await column_service.update_column(db, column, payload)
    await broadcast_board_event(column.board_id, "column.updated", ColumnRead.model_validate(column).model_dump(mode="json"))
    return column


@router.delete("/columns/{column_id}", status_code=204)
async def delete_column(
    column: Column = Depends(get_editable_column),
    db: AsyncSession = Depends(get_db_session),
) -> None:
    board_id, column_id = column.board_id, column.id
    await column_service.delete_column(db, column)
    await broadcast_board_event(board_id, "column.deleted", {"id": str(column_id)})
