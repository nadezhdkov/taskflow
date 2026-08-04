from datetime import datetime
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field


class ColumnCreate(BaseModel):
    name: str = Field(..., min_length=1, max_length=80)
    position: float | None = None


class ColumnUpdate(BaseModel):
    name: str | None = Field(None, min_length=1, max_length=80)
    position: float | None = None


class ColumnRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: UUID
    board_id: UUID
    name: str
    position: float
    created_at: datetime
    updated_at: datetime
