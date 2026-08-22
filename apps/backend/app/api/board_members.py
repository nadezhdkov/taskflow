import uuid

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import get_board_as_owner, get_db_session, get_owned_board
from app.core.ws_manager import broadcast_board_event
from app.models.board import Board
from app.schemas.board_member import BoardMemberRead, BoardMemberUpdate
from app.services import board_member_service

router = APIRouter(tags=["board-members"])


@router.get("/boards/{board_id}/members", response_model=list[BoardMemberRead])
async def list_members(
    board: Board = Depends(get_owned_board),
    db: AsyncSession = Depends(get_db_session),
):
    return await board_member_service.list_members(db, board.id)


@router.patch("/boards/{board_id}/members/{user_id}", response_model=BoardMemberRead)
async def update_member_role(
    user_id: uuid.UUID,
    payload: BoardMemberUpdate,
    board: Board = Depends(get_board_as_owner),
    db: AsyncSession = Depends(get_db_session),
):
    member = await board_member_service.get_membership(db, board.id, user_id)
    if member is None:
        raise HTTPException(status_code=404, detail="Member not found")
    member = await board_member_service.update_role(db, member, payload.role)
    await broadcast_board_event(
        board.id, "member.role_changed", BoardMemberRead.model_validate(member).model_dump(mode="json")
    )
    return member


@router.delete("/boards/{board_id}/members/{user_id}", status_code=204)
async def remove_member(
    user_id: uuid.UUID,
    board: Board = Depends(get_board_as_owner),
    db: AsyncSession = Depends(get_db_session),
) -> None:
    member = await board_member_service.get_membership(db, board.id, user_id)
    if member is None:
        raise HTTPException(status_code=404, detail="Member not found")
    await board_member_service.remove_member(db, member)
    await broadcast_board_event(board.id, "member.removed", {"user_id": str(user_id)})
