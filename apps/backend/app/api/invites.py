import uuid

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import get_board_as_owner, get_current_user_id, get_db_session
from app.core.ws_manager import broadcast_board_event
from app.models.board import Board
from app.models.board_invite import InviteStatus
from app.schemas.board_invite import BoardInviteCreate, BoardInviteRead
from app.schemas.board_member import BoardMemberRead
from app.services import board_invite_service, board_member_service

router = APIRouter(tags=["invites"])


@router.post("/boards/{board_id}/invites", response_model=BoardInviteRead, status_code=201)
async def create_invite(
    payload: BoardInviteCreate,
    board: Board = Depends(get_board_as_owner),
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
):
    return await board_invite_service.create_invite(db, board.id, user_id, payload.email, payload.role)


@router.get("/invites", response_model=list[BoardInviteRead])
async def list_my_invites(
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
):
    return await board_invite_service.list_my_invites(db, user_id)


async def _get_own_pending_invite(invite_id: uuid.UUID, db: AsyncSession, user_id: uuid.UUID):
    invite = await board_invite_service.get_invite(db, invite_id)
    if invite is None or invite.user_id != user_id or invite.status != InviteStatus.pending:
        raise HTTPException(status_code=404, detail="Invite not found")
    return invite


@router.post("/invites/{invite_id}/accept", response_model=BoardInviteRead)
async def accept_invite(
    invite_id: uuid.UUID,
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
):
    invite = await _get_own_pending_invite(invite_id, db, user_id)
    board_id = invite.board_id
    invite = await board_invite_service.accept_invite(db, invite)
    member = await board_member_service.get_membership(db, board_id, user_id)
    if member is not None:
        await broadcast_board_event(
            board_id, "member.added", BoardMemberRead.model_validate(member).model_dump(mode="json")
        )
    return invite


@router.post("/invites/{invite_id}/decline", response_model=BoardInviteRead)
async def decline_invite(
    invite_id: uuid.UUID,
    db: AsyncSession = Depends(get_db_session),
    user_id: uuid.UUID = Depends(get_current_user_id),
):
    invite = await _get_own_pending_invite(invite_id, db, user_id)
    return await board_invite_service.decline_invite(db, invite)
