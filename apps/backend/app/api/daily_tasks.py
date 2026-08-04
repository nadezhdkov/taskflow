import uuid

from fastapi import APIRouter, Depends
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import get_current_user_id, get_db_session
from app.models.task import Task
from app.schemas.task import TaskRead
from app.services import task_service

router = APIRouter(tags=["daily-tasks"])


@router.get("/tasks/today", response_model=list[TaskRead])
async def get_today(
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
) -> list[Task]:
    return await task_service.today_tasks(db, user_id)


@router.get("/tasks/overdue", response_model=list[TaskRead])
async def get_overdue(
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
) -> list[Task]:
    return await task_service.overdue_tasks(db, user_id)


@router.get("/tasks/upcoming", response_model=list[TaskRead])
async def get_upcoming(
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
) -> list[Task]:
    return await task_service.upcoming_tasks(db, user_id)
