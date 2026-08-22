import uuid

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.board_member import BoardMember


async def get_membership(db: AsyncSession, board_id: uuid.UUID, user_id: uuid.UUID) -> BoardMember | None:
    result = await db.execute(
        select(BoardMember).where(BoardMember.board_id == board_id, BoardMember.user_id == user_id)
    )
    return result.scalars().first()


async def get_by_id(db: AsyncSession, member_id: uuid.UUID) -> BoardMember | None:
    return await db.get(BoardMember, member_id)


async def list_by_board(db: AsyncSession, board_id: uuid.UUID) -> list[BoardMember]:
    result = await db.execute(
        select(BoardMember).where(BoardMember.board_id == board_id).order_by(BoardMember.created_at)
    )
    return list(result.scalars().all())


async def create(db: AsyncSession, member: BoardMember) -> BoardMember:
    db.add(member)
    await db.commit()
    await db.refresh(member)
    return member


async def update_role(db: AsyncSession, member: BoardMember, role: str) -> BoardMember:
    member.role = role
    await db.commit()
    await db.refresh(member)
    return member


async def delete(db: AsyncSession, member: BoardMember) -> None:
    await db.delete(member)
    await db.commit()
