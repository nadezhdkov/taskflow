from datetime import datetime
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field


_COLOR_PATTERN = r"^#[0-9A-Fa-f]{6}$"


class BoardCreate(BaseModel):
    name: str = Field(..., min_length=1, max_length=120)
    description: str | None = Field(None, max_length=2000)
    parent_board_id: UUID | None = None
    color: str | None = Field(None, pattern=_COLOR_PATTERN)


class BoardUpdate(BaseModel):
    name: str | None = Field(None, min_length=1, max_length=120)
    description: str | None = Field(None, max_length=2000)
    color: str | None = Field(None, pattern=_COLOR_PATTERN)


class BoardRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: UUID
    name: str
    description: str | None
    owner_id: UUID
    parent_board_id: UUID | None
    color: str | None
    image_url: str | None
    created_at: datetime
    updated_at: datetime
