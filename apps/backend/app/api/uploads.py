from fastapi import APIRouter, Depends, File, UploadFile
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import get_db_session, get_editable_task
from app.models.task import Task
from app.schemas.task import TaskRead
from app.services import upload_service

router = APIRouter(tags=["uploads"])


@router.post("/tasks/{task_id}/banner", response_model=TaskRead)
async def upload_banner(
    task: Task = Depends(get_editable_task),
    db: AsyncSession = Depends(get_db_session),
    file: UploadFile = File(...),
) -> Task:
    return await upload_service.upload_banner(db, task, file)


@router.delete("/tasks/{task_id}/banner", response_model=TaskRead)
async def delete_banner(
    task: Task = Depends(get_editable_task),
    db: AsyncSession = Depends(get_db_session),
) -> Task:
    return await upload_service.remove_banner(db, task)
