from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import (
    get_db_session,
    get_editable_checklist,
    get_editable_checklist_item,
    get_editable_task,
    get_owned_task,
)
from app.models.checklist import Checklist, ChecklistItem
from app.models.task import Task
from app.schemas.checklist import (
    ChecklistCreate,
    ChecklistItemCreate,
    ChecklistItemRead,
    ChecklistItemUpdate,
    ChecklistRead,
    ChecklistUpdate,
)
from app.services import checklist_service

router = APIRouter(tags=["checklists"])


@router.get("/tasks/{task_id}/checklists", response_model=list[ChecklistRead])
async def list_checklists(
    task: Task = Depends(get_owned_task),
    db: AsyncSession = Depends(get_db_session),
) -> list[Checklist]:
    return await checklist_service.list_checklists(db, task.id)


@router.post("/tasks/{task_id}/checklists", response_model=ChecklistRead, status_code=201)
async def create_checklist(
    payload: ChecklistCreate,
    task: Task = Depends(get_editable_task),
    db: AsyncSession = Depends(get_db_session),
) -> Checklist:
    return await checklist_service.create_checklist(db, task.id, payload)


@router.patch("/checklists/{checklist_id}", response_model=ChecklistRead)
async def update_checklist(
    payload: ChecklistUpdate,
    checklist: Checklist = Depends(get_editable_checklist),
    db: AsyncSession = Depends(get_db_session),
) -> Checklist:
    return await checklist_service.update_checklist(db, checklist, payload)


@router.delete("/checklists/{checklist_id}", status_code=204)
async def delete_checklist(
    checklist: Checklist = Depends(get_editable_checklist),
    db: AsyncSession = Depends(get_db_session),
) -> None:
    await checklist_service.delete_checklist(db, checklist)


@router.post("/checklists/{checklist_id}/items", response_model=ChecklistItemRead, status_code=201)
async def create_item(
    payload: ChecklistItemCreate,
    checklist: Checklist = Depends(get_editable_checklist),
    db: AsyncSession = Depends(get_db_session),
) -> ChecklistItem:
    return await checklist_service.create_item(db, checklist.id, payload)


@router.patch("/checklist-items/{item_id}", response_model=ChecklistItemRead)
async def update_item(
    payload: ChecklistItemUpdate,
    item: ChecklistItem = Depends(get_editable_checklist_item),
    db: AsyncSession = Depends(get_db_session),
) -> ChecklistItem:
    return await checklist_service.update_item(db, item, payload)


@router.delete("/checklist-items/{item_id}", status_code=204)
async def delete_item(
    item: ChecklistItem = Depends(get_editable_checklist_item),
    db: AsyncSession = Depends(get_db_session),
) -> None:
    await checklist_service.delete_item(db, item)
