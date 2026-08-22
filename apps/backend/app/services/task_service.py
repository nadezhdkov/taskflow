import uuid
from datetime import UTC, date, datetime

from fastapi import HTTPException
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.task import Task
from app.repositories import board_member_repository, label_repository, task_repository
from app.schemas.task import TaskCreate, TaskUpdate

DEFAULT_PAGE_SIZE = 20


async def list_tasks(
    db: AsyncSession,
    board_id: uuid.UUID,
    page: int = 1,
    page_size: int = DEFAULT_PAGE_SIZE,
    sort_by: str = "position",
    sort_dir: str = "asc",
) -> tuple[list[Task], int]:
    return await task_repository.list_by_board(db, board_id, page, page_size, sort_by, sort_dir)


async def get_task(db: AsyncSession, task_id: uuid.UUID) -> Task | None:
    return await task_repository.get_by_id(db, task_id)


async def _validate_assignee(db: AsyncSession, board_id: uuid.UUID, assignee_id: uuid.UUID) -> None:
    member = await board_member_repository.get_membership(db, board_id, assignee_id)
    if member is None:
        raise HTTPException(status_code=422, detail="O responsável precisa ser membro do board")


async def create_task(
    db: AsyncSession, board_id: uuid.UUID, created_by_id: uuid.UUID, payload: TaskCreate
) -> Task:
    if payload.assignee_id is not None:
        await _validate_assignee(db, board_id, payload.assignee_id)

    position = payload.position
    if position is None:
        position = await task_repository.max_position(db, payload.column_id) + 1.0
    task = Task(
        board_id=board_id,
        created_by_id=created_by_id,
        assignee_id=payload.assignee_id,
        title=payload.title,
        description=payload.description,
        priority=payload.priority,
        due_date=payload.due_date,
        column_id=payload.column_id,
        position=position,
    )
    return await task_repository.create(db, task)


async def update_task(db: AsyncSession, task: Task, payload: TaskUpdate) -> Task:
    # position defaults to end-of-column when moved to a new column without an
    # explicit fractional position (the client computes the midpoint between
    # the two neighboring cards when dropping between them; this is the
    # fallback for "drop at end of column").
    position = payload.position
    if payload.column_id is not None and payload.column_id != task.column_id and position is None:
        position = await task_repository.max_position(db, payload.column_id) + 1.0

    task = await task_repository.update(
        db,
        task,
        title=payload.title,
        description=payload.description,
        priority=payload.priority,
        due_date=payload.due_date,
        column_id=payload.column_id,
        position=position,
    )

    if payload.completed is not None:
        completed_at = datetime.now(UTC) if payload.completed else None
        task = await task_repository.set_completed_at(db, task, completed_at)

    # `assignee_id` explícito no corpo (mesmo `null`, para desatribuir) é
    # tratado à parte porque a checagem genérica de "ignora se for None" do
    # repositório não distingue "não veio no PATCH" de "veio null".
    if "assignee_id" in payload.model_fields_set:
        if payload.assignee_id is not None:
            await _validate_assignee(db, task.board_id, payload.assignee_id)
        task = await task_repository.set_assignee(db, task, payload.assignee_id)

    if payload.label_ids is not None:
        task.labels = await label_repository.list_by_ids(db, task.board_id, payload.label_ids)
        await db.commit()
        await db.refresh(task, attribute_names=["labels"])

    return task


async def delete_task(db: AsyncSession, task: Task) -> None:
    await task_repository.delete(db, task)


async def today_tasks(db: AsyncSession, user_id: uuid.UUID) -> list[Task]:
    return await task_repository.list_today(db, user_id, date.today())


async def overdue_tasks(db: AsyncSession, user_id: uuid.UUID) -> list[Task]:
    return await task_repository.list_overdue(db, user_id, date.today())


async def upcoming_tasks(db: AsyncSession, user_id: uuid.UUID) -> list[Task]:
    return await task_repository.list_upcoming(db, user_id, date.today())
