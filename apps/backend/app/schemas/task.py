from datetime import date, datetime
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field

from app.models.task import Priority
from app.schemas.auth import UserRead
from app.schemas.checklist import ChecklistRead
from app.schemas.comment import CommentRead
from app.schemas.label import LabelRead


class TaskCreate(BaseModel):
    title: str = Field(..., min_length=1, max_length=200)
    description: str | None = Field(None, max_length=50000)
    priority: Priority = Priority.normal
    due_date: date | None = None
    column_id: UUID
    position: float | None = None
    assignee_id: UUID | None = None


class TaskUpdate(BaseModel):
    title: str | None = Field(None, min_length=1, max_length=200)
    description: str | None = Field(None, max_length=50000)
    priority: Priority | None = None
    due_date: date | None = None
    column_id: UUID | None = None
    position: float | None = None
    completed: bool | None = None
    label_ids: list[UUID] | None = None
    assignee_id: UUID | None = None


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
    created_by_id: UUID
    assignee: UserRead | None
    completed_at: datetime | None
    banner_image_url: str | None
    created_at: datetime
    updated_at: datetime
    labels: list[LabelRead] = []
    checklists: list[ChecklistRead] = []
    comments: list[CommentRead] = []
