import uuid

from fastapi import HTTPException
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.board_member import BoardMember, BoardRole
from app.repositories import board_member_repository


async def get_membership(db: AsyncSession, board_id: uuid.UUID, user_id: uuid.UUID) -> BoardMember | None:
    return await board_member_repository.get_membership(db, board_id, user_id)


async def list_members(db: AsyncSession, board_id: uuid.UUID) -> list[BoardMember]:
    return await board_member_repository.list_by_board(db, board_id)


async def get_member(db: AsyncSession, member_id: uuid.UUID) -> BoardMember | None:
    return await board_member_repository.get_by_id(db, member_id)


async def add_member(db: AsyncSession, board_id: uuid.UUID, user_id: uuid.UUID, role: BoardRole) -> BoardMember:
    return await board_member_repository.create(db, BoardMember(board_id=board_id, user_id=user_id, role=role))


async def update_role(db: AsyncSession, member: BoardMember, role: BoardRole) -> BoardMember:
    if member.role == BoardRole.owner and role != BoardRole.owner:
        raise HTTPException(status_code=409, detail="Não é possível rebaixar o dono do board")
    return await board_member_repository.update_role(db, member, role)


async def remove_member(db: AsyncSession, member: BoardMember) -> None:
    if member.role == BoardRole.owner:
        raise HTTPException(status_code=409, detail="Não é possível remover o dono do board")
    await board_member_repository.delete(db, member)
