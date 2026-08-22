import uuid

from sqlalchemy.ext.asyncio import AsyncSession

from app.models.label import Label
from app.repositories import label_repository
from app.schemas.label import LabelCreate, LabelUpdate


async def list_labels(db: AsyncSession, board_id: uuid.UUID) -> list[Label]:
    return await label_repository.list_by_board(db, board_id)


async def get_label(db: AsyncSession, label_id: uuid.UUID) -> Label | None:
    return await label_repository.get_by_id(db, label_id)


async def create_label(db: AsyncSession, board_id: uuid.UUID, payload: LabelCreate) -> Label:
    label = Label(board_id=board_id, name=payload.name, color=payload.color)
    return await label_repository.create(db, label)


async def update_label(db: AsyncSession, label: Label, payload: LabelUpdate) -> Label:
    return await label_repository.update(db, label, name=payload.name, color=payload.color)


async def delete_label(db: AsyncSession, label: Label) -> None:
    await label_repository.delete(db, label)
