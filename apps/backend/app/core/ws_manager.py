import uuid

from fastapi import WebSocket


class ConnectionManager:
    """Registro em memória de conexões WebSocket por board — um processo só,
    sem Redis, coerente com a escala atual do projeto (ver plano de
    colaboração)."""

    def __init__(self) -> None:
        self._connections: dict[uuid.UUID, set[WebSocket]] = {}

    async def connect(self, board_id: uuid.UUID, websocket: WebSocket) -> None:
        await websocket.accept()
        self._connections.setdefault(board_id, set()).add(websocket)

    def disconnect(self, board_id: uuid.UUID, websocket: WebSocket) -> None:
        connections = self._connections.get(board_id)
        if connections is None:
            return
        connections.discard(websocket)
        if not connections:
            self._connections.pop(board_id, None)

    async def broadcast(self, board_id: uuid.UUID, event: dict) -> None:
        connections = self._connections.get(board_id)
        if not connections:
            return
        stale = []
        for ws in connections:
            try:
                await ws.send_json(event)
            except Exception:
                stale.append(ws)
        for ws in stale:
            connections.discard(ws)


ws_manager = ConnectionManager()


async def broadcast_board_event(board_id: uuid.UUID, event_type: str, payload: dict) -> None:
    await ws_manager.broadcast(board_id, {"type": event_type, "payload": payload})
