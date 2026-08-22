from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import get_db_session, get_editable_board, get_editable_label, get_owned_board
from app.models.board import Board
from app.models.label import Label
from app.schemas.label import LabelCreate, LabelRead, LabelUpdate
from app.services import label_service

router = APIRouter(tags=["labels"])


@router.get("/boards/{board_id}/labels", response_model=list[LabelRead])
async def list_labels(
    board: Board = Depends(get_owned_board),
    db: AsyncSession = Depends(get_db_session),
) -> list[Label]:
    return await label_service.list_labels(db, board.id)


@router.post("/boards/{board_id}/labels", response_model=LabelRead, status_code=201)
async def create_label(
    payload: LabelCreate,
    board: Board = Depends(get_editable_board),
    db: AsyncSession = Depends(get_db_session),
) -> Label:
    return await label_service.create_label(db, board.id, payload)


@router.patch("/labels/{label_id}", response_model=LabelRead)
async def update_label(
    payload: LabelUpdate,
    label: Label = Depends(get_editable_label),
    db: AsyncSession = Depends(get_db_session),
) -> Label:
    return await label_service.update_label(db, label, payload)


@router.delete("/labels/{label_id}", status_code=204)
async def delete_label(
    label: Label = Depends(get_editable_label),
    db: AsyncSession = Depends(get_db_session),
) -> None:
    await label_service.delete_label(db, label)
