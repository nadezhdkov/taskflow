from datetime import datetime
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field


class ChecklistItemCreate(BaseModel):
    title: str = Field(..., min_length=1, max_length=300)
    position: float | None = None


class ChecklistItemUpdate(BaseModel):
    title: str | None = Field(None, min_length=1, max_length=300)
    done: bool | None = None
    position: float | None = None


class ChecklistItemRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: UUID
    checklist_id: UUID
    title: str
    done: bool
    position: float
    created_at: datetime


class ChecklistCreate(BaseModel):
    title: str = Field(..., min_length=1, max_length=120)
    position: float | None = None


class ChecklistUpdate(BaseModel):
    title: str | None = Field(None, min_length=1, max_length=120)
    position: float | None = None


class ChecklistRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: UUID
    task_id: UUID
    title: str
    position: float
    created_at: datetime
    items: list[ChecklistItemRead] = []
