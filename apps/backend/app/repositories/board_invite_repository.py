import uuid
from datetime import datetime

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.board_invite import BoardInvite, InviteStatus


async def get_by_id(db: AsyncSession, invite_id: uuid.UUID) -> BoardInvite | None:
    return await db.get(BoardInvite, invite_id)


async def get_pending_for_board_and_user(
    db: AsyncSession, board_id: uuid.UUID, user_id: uuid.UUID
) -> BoardInvite | None:
    result = await db.execute(
        select(BoardInvite).where(
            BoardInvite.board_id == board_id,
            BoardInvite.user_id == user_id,
            BoardInvite.status == InviteStatus.pending,
        )
    )
    return result.scalars().first()


async def list_pending_for_user(db: AsyncSession, user_id: uuid.UUID) -> list[BoardInvite]:
    result = await db.execute(
        select(BoardInvite)
        .where(BoardInvite.user_id == user_id, BoardInvite.status == InviteStatus.pending)
        .order_by(BoardInvite.created_at)
    )
    return list(result.scalars().all())


async def create(db: AsyncSession, invite: BoardInvite) -> BoardInvite:
    db.add(invite)
    await db.commit()
    await db.refresh(invite)
    return invite


async def set_status(db: AsyncSession, invite: BoardInvite, status: InviteStatus, responded_at: datetime) -> BoardInvite:
    invite.status = status
    invite.responded_at = responded_at
    await db.commit()
    await db.refresh(invite)
    return invite
