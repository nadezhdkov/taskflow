import uuid

from fastapi import APIRouter, Depends, Query, WebSocket, WebSocketDisconnect
from jwt import InvalidTokenError
from sqlalchemy.ext.asyncio import AsyncSession

from app.api.deps import get_db_session
from app.core.security import decode_access_token
from app.core.ws_manager import ws_manager
from app.services import board_member_service

router = APIRouter(tags=["realtime"])


@router.websocket("/ws/boards/{board_id}")
async def board_ws(
    websocket: WebSocket,
    board_id: uuid.UUID,
    token: str = Query(...),
    db: AsyncSession = Depends(get_db_session),
) -> None:
    try:
        payload = decode_access_token(token)
        user_id = uuid.UUID(payload["sub"])
    except (InvalidTokenError, KeyError, ValueError):
        await websocket.close(code=4401)
        return

    member = await board_member_service.get_membership(db, board_id, user_id)
    if member is None:
        await websocket.close(code=4404)
        return

    await ws_manager.connect(board_id, websocket)
    try:
        while True:
            # Broadcast é sempre servidor -> cliente nesta fase; só mantemos
            # a conexão viva até o cliente desconectar.
            await websocket.receive_text()
    except WebSocketDisconnect:
        pass
    finally:
        ws_manager.disconnect(board_id, websocket)
