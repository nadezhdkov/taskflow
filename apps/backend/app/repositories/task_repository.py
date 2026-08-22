import uuid
from datetime import date

from sqlalchemy import asc, desc, func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.task import Task

# Allowlist: only these columns may be used for dynamic ORDER BY, never a raw
# user-supplied string interpolated into SQL.
SORTABLE_COLUMNS = {
    "created_at": Task.created_at,
    "due_date": Task.due_date,
    "position": Task.position,
    "priority": Task.priority,
}


async def get_by_id(db: AsyncSession, task_id: uuid.UUID) -> Task | None:
    return await db.get(Task, task_id)


async def list_by_board(
    db: AsyncSession,
    board_id: uuid.UUID,
    page: int,
    page_size: int,
    sort_by: str = "position",
    sort_dir: str = "asc",
) -> tuple[list[Task], int]:
    sort_column = SORTABLE_COLUMNS.get(sort_by, Task.position)
    order = desc(sort_column) if sort_dir == "desc" else asc(sort_column)

    base_query = select(Task).where(Task.board_id == board_id)
    total = (await db.execute(select(func.count()).select_from(base_query.subquery()))).scalar_one()

    result = await db.execute(
        base_query.order_by(order).offset((page - 1) * page_size).limit(page_size)
    )
    return list(result.scalars().all()), total


async def max_position(db: AsyncSession, column_id: uuid.UUID) -> float:
    result = await db.execute(select(func.max(Task.position)).where(Task.column_id == column_id))
    return result.scalar() or 0.0


async def create(db: AsyncSession, task: Task) -> Task:
    db.add(task)
    await db.commit()
    await db.refresh(task)
    return task


async def update(db: AsyncSession, task: Task, **fields: object) -> Task:
    for key, value in fields.items():
        if value is not None:
            setattr(task, key, value)
    await db.commit()
    await db.refresh(task)
    return task


async def set_completed_at(db: AsyncSession, task: Task, completed_at: object) -> Task:
    task.completed_at = completed_at
    await db.commit()
    await db.refresh(task)
    return task


async def set_assignee(db: AsyncSession, task: Task, assignee_id: uuid.UUID | None) -> Task:
    task.assignee_id = assignee_id
    await db.commit()
    await db.refresh(task)
    return task


async def delete(db: AsyncSession, task: Task) -> None:
    await db.delete(task)
    await db.commit()


def _assigned_query(user_id: uuid.UUID):
    # "Minhas tarefas" na Visão Diária agora significa "atribuídas a mim" —
    # faz sentido num board compartilhado, onde eu posso ter acesso a boards
    # sem ser o responsável por toda tarefa neles.
    return select(Task).where(Task.assignee_id == user_id)


async def list_today(db: AsyncSession, user_id: uuid.UUID, today: date) -> list[Task]:
    query = _assigned_query(user_id).where(Task.due_date == today).order_by(Task.priority)
    return list((await db.execute(query)).scalars().all())


async def list_overdue(db: AsyncSession, user_id: uuid.UUID, today: date) -> list[Task]:
    query = (
        _assigned_query(user_id)
        .where(Task.due_date < today, Task.completed_at.is_(None))
        .order_by(Task.due_date)
    )
    return list((await db.execute(query)).scalars().all())


async def list_upcoming(db: AsyncSession, user_id: uuid.UUID, today: date) -> list[Task]:
    query = _assigned_query(user_id).where(Task.due_date > today).order_by(Task.due_date)
    return list((await db.execute(query)).scalars().all())
