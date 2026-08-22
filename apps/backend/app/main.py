from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from slowapi import _rate_limit_exceeded_handler
from slowapi.errors import RateLimitExceeded
from slowapi.middleware import SlowAPIMiddleware

from app.api import (
    auth,
    board_members,
    board_ws,
    boards,
    checklists,
    columns,
    comments,
    daily_tasks,
    health,
    invites,
    labels,
    tasks,
    uploads,
)
from app.core.config import get_settings
from app.core.logging import configure_logging, request_logging_middleware
from app.core.rate_limit import limiter

settings = get_settings()
configure_logging()

app = FastAPI(title="TaskFlow API", version="0.1.0")

app.state.limiter = limiter
app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)
app.add_middleware(SlowAPIMiddleware)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins_list,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.middleware("http")(request_logging_middleware)

app.mount("/uploads", StaticFiles(directory=str(settings.uploads_path)), name="uploads")

app.include_router(auth.router)
app.include_router(health.router)
app.include_router(boards.router)
app.include_router(board_members.router)
app.include_router(invites.router)
app.include_router(columns.router)
app.include_router(labels.router)
app.include_router(checklists.router)
app.include_router(comments.router)
app.include_router(uploads.router)
# Registered before tasks.router: /tasks/today|overdue|upcoming must match
# before the generic /tasks/{task_id} pattern.
app.include_router(daily_tasks.router)
app.include_router(tasks.router)
app.include_router(board_ws.router)
