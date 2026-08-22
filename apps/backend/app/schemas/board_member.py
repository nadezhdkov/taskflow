from datetime import datetime
from uuid import UUID

from pydantic import BaseModel, ConfigDict

from app.models.board_member import BoardRole
from app.schemas.auth import UserRead


class BoardMemberUpdate(BaseModel):
    role: BoardRole


class BoardMemberRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: UUID
    board_id: UUID
    user: UserRead
    role: BoardRole
    created_at: datetime
