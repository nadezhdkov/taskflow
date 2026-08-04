from datetime import date, datetime
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field

from app.models.task import Priority


class TaskCreate(BaseModel):
    title: str = Field(..., min_length=1, max_length=200)
    description: str | None = Field(None, max_length=4000)
    priority: Priority = Priority.normal
    due_date: date | None = None
    column_id: UUID
    position: float | None = None


class TaskUpdate(BaseModel):
    title: str | None = Field(None, min_length=1, max_length=200)
    description: str | None = Field(None, max_length=4000)
    priority: Priority | None = None
    due_date: date | None = None
    column_id: UUID | None = None
    position: float | None = None
    completed: bool | None = None


class TaskRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: UUID
    title: str
    description: str | None
    priority: Priority
    due_date: date | None
    board_id: UUID
    column_id: UUID
    position: float
    user_id: UUID
    completed_at: datetime | None
    created_at: datetime
    updated_at: datetime
