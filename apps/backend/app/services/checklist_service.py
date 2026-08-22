import uuid

from sqlalchemy.ext.asyncio import AsyncSession

from app.models.checklist import Checklist, ChecklistItem
from app.repositories import checklist_repository
from app.schemas.checklist import ChecklistCreate, ChecklistItemCreate, ChecklistItemUpdate, ChecklistUpdate


async def list_checklists(db: AsyncSession, task_id: uuid.UUID) -> list[Checklist]:
    return await checklist_repository.list_by_task(db, task_id)


async def get_checklist(db: AsyncSession, checklist_id: uuid.UUID) -> Checklist | None:
    return await checklist_repository.get_checklist_by_id(db, checklist_id)


async def create_checklist(db: AsyncSession, task_id: uuid.UUID, payload: ChecklistCreate) -> Checklist:
    position = payload.position
    if position is None:
        position = await checklist_repository.max_checklist_position(db, task_id) + 1.0
    checklist = Checklist(task_id=task_id, title=payload.title, position=position)
    return await checklist_repository.create_checklist(db, checklist)


async def update_checklist(db: AsyncSession, checklist: Checklist, payload: ChecklistUpdate) -> Checklist:
    return await checklist_repository.update_checklist(
        db, checklist, title=payload.title, position=payload.position
    )


async def delete_checklist(db: AsyncSession, checklist: Checklist) -> None:
    await checklist_repository.delete_checklist(db, checklist)


async def get_item(db: AsyncSession, item_id: uuid.UUID) -> ChecklistItem | None:
    return await checklist_repository.get_item_by_id(db, item_id)


async def create_item(
    db: AsyncSession, checklist_id: uuid.UUID, payload: ChecklistItemCreate
) -> ChecklistItem:
    position = payload.position
    if position is None:
        position = await checklist_repository.max_item_position(db, checklist_id) + 1.0
    item = ChecklistItem(checklist_id=checklist_id, title=payload.title, position=position)
    return await checklist_repository.create_item(db, item)


async def update_item(db: AsyncSession, item: ChecklistItem, payload: ChecklistItemUpdate) -> ChecklistItem:
    return await checklist_repository.update_item(
        db, item, title=payload.title, done=payload.done, position=payload.position
    )


async def delete_item(db: AsyncSession, item: ChecklistItem) -> None:
    await checklist_repository.delete_item(db, item)
