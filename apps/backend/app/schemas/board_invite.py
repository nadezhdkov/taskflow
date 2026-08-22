from datetime import datetime
from uuid import UUID

from pydantic import BaseModel, ConfigDict, EmailStr

from app.models.board_invite import InviteStatus
from app.models.board_member import BoardRole
from app.schemas.auth import UserRead
from app.schemas.board import BoardRead


class BoardInviteCreate(BaseModel):
    email: EmailStr
    role: BoardRole = BoardRole.editor


class BoardInviteRead(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: UUID
    board: BoardRead
    invited_by: UserRead
    role: BoardRole
    status: InviteStatus
    created_at: datetime
