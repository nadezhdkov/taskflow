from fastapi import APIRouter, Depends, Query

from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import get_db_session, get_owned_board, get_owned_task
from app.models.board import Board
from app.models.task import Task
from app.schemas.common import Page, SortDir, TaskSortField
from app.schemas.task import TaskCreate, TaskRead, TaskUpdate
from app.services import task_service

router = APIRouter(tags=["tasks"])


@router.get("/boards/{board_id}/tasks", response_model=Page[TaskRead])
async def list_tasks(
    board: Board = Depends(get_owned_board),
    db: AsyncSession = Depends(get_db_session),
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    sort_by: TaskSortField = "position",
    sort_dir: SortDir = "asc",
) -> Page[TaskRead]:
    items, total = await task_service.list_tasks(db, board.id, page, page_size, sort_by, sort_dir)
    return Page(items=items, total=total, page=page, page_size=page_size)


@router.post("/boards/{board_id}/tasks", response_model=TaskRead, status_code=201)
async def create_task(
    payload: TaskCreate,
    board: Board = Depends(get_owned_board),
    db: AsyncSession = Depends(get_db_session),
) -> Task:
    return await task_service.create_task(db, board.id, board.owner_id, payload)


@router.get("/tasks/{task_id}", response_model=TaskRead)
async def get_task(task: Task = Depends(get_owned_task)) -> Task:
    return task


@router.patch("/tasks/{task_id}", response_model=TaskRead)
async def update_task(
    payload: TaskUpdate,
    task: Task = Depends(get_owned_task),
    db: AsyncSession = Depends(get_db_session),
) -> Task:
    return await task_service.update_task(db, task, payload)


@router.delete("/tasks/{task_id}", status_code=204)
async def delete_task(
    task: Task = Depends(get_owned_task),
    db: AsyncSession = Depends(get_db_session),
) -> None:
    await task_service.delete_task(db, task)
