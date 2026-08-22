import uuid
from datetime import UTC, datetime

from fastapi import HTTPException
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.board_invite import BoardInvite, InviteStatus
from app.models.board_member import BoardMember, BoardRole
from app.repositories import board_invite_repository, board_member_repository, user_repository


async def create_invite(
    db: AsyncSession, board_id: uuid.UUID, invited_by_id: uuid.UUID, email: str, role: BoardRole
) -> BoardInvite:
    user = await user_repository.get_by_email(db, email)
    if user is None:
        raise HTTPException(status_code=404, detail="Nenhuma conta TaskFlow encontrada com esse e-mail")

    existing_member = await board_member_repository.get_membership(db, board_id, user.id)
    if existing_member is not None:
        raise HTTPException(status_code=409, detail="Essa pessoa já é membro do board")

    existing_invite = await board_invite_repository.get_pending_for_board_and_user(db, board_id, user.id)
    if existing_invite is not None:
        raise HTTPException(status_code=409, detail="Já existe um convite pendente para essa pessoa")

    invite = BoardInvite(board_id=board_id, user_id=user.id, invited_by_id=invited_by_id, role=role)
    return await board_invite_repository.create(db, invite)


async def get_invite(db: AsyncSession, invite_id: uuid.UUID) -> BoardInvite | None:
    return await board_invite_repository.get_by_id(db, invite_id)


async def list_my_invites(db: AsyncSession, user_id: uuid.UUID) -> list[BoardInvite]:
    return await board_invite_repository.list_pending_for_user(db, user_id)


async def accept_invite(db: AsyncSession, invite: BoardInvite) -> BoardInvite:
    await board_member_repository.create(
        db, BoardMember(board_id=invite.board_id, user_id=invite.user_id, role=invite.role)
    )
    return await board_invite_repository.set_status(db, invite, InviteStatus.accepted, datetime.now(UTC))


async def decline_invite(db: AsyncSession, invite: BoardInvite) -> BoardInvite:
    return await board_invite_repository.set_status(db, invite, InviteStatus.declined, datetime.now(UTC))
