import uuid

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.models.checklist import Checklist, ChecklistItem


async def get_checklist_by_id(db: AsyncSession, checklist_id: uuid.UUID) -> Checklist | None:
    result = await db.execute(
        select(Checklist).options(selectinload(Checklist.items)).where(Checklist.id == checklist_id)
    )
    return result.scalar_one_or_none()


async def list_by_task(db: AsyncSession, task_id: uuid.UUID) -> list[Checklist]:
    result = await db.execute(
        select(Checklist)
        .options(selectinload(Checklist.items))
        .where(Checklist.task_id == task_id)
        .order_by(Checklist.position)
    )
    return list(result.scalars().all())


async def max_checklist_position(db: AsyncSession, task_id: uuid.UUID) -> float:
    result = await db.execute(select(func.max(Checklist.position)).where(Checklist.task_id == task_id))
    return result.scalar() or 0.0


async def create_checklist(db: AsyncSession, checklist: Checklist) -> Checklist:
    db.add(checklist)
    await db.commit()
    await db.refresh(checklist, attribute_names=["items"])
    return checklist


async def update_checklist(db: AsyncSession, checklist: Checklist, **fields: object) -> Checklist:
    for key, value in fields.items():
        if value is not None:
            setattr(checklist, key, value)
    await db.commit()
    await db.refresh(checklist, attribute_names=["items"])
    return checklist


async def delete_checklist(db: AsyncSession, checklist: Checklist) -> None:
    await db.delete(checklist)
    await db.commit()


async def get_item_by_id(db: AsyncSession, item_id: uuid.UUID) -> ChecklistItem | None:
    return await db.get(ChecklistItem, item_id)


async def max_item_position(db: AsyncSession, checklist_id: uuid.UUID) -> float:
    result = await db.execute(
        select(func.max(ChecklistItem.position)).where(ChecklistItem.checklist_id == checklist_id)
    )
    return result.scalar() or 0.0


async def create_item(db: AsyncSession, item: ChecklistItem) -> ChecklistItem:
    db.add(item)
    await db.commit()
    await db.refresh(item)
    return item


async def update_item(db: AsyncSession, item: ChecklistItem, **fields: object) -> ChecklistItem:
    for key, value in fields.items():
        if value is not None:
            setattr(item, key, value)
    await db.commit()
    await db.refresh(item)
    return item


async def delete_item(db: AsyncSession, item: ChecklistItem) -> None:
    await db.delete(item)
    await db.commit()
