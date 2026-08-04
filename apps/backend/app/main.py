from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api import boards, columns, daily_tasks, health, tasks
from app.core.config import get_settings
from app.core.logging import configure_logging, request_logging_middleware

settings = get_settings()
configure_logging()

app = FastAPI(title="TaskFlow API", version="0.1.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins_list,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.middleware("http")(request_logging_middleware)

app.include_router(health.router)
app.include_router(boards.router)
app.include_router(columns.router)
# Registered before tasks.router: /tasks/today|overdue|upcoming must match
# before the generic /tasks/{task_id} pattern.
app.include_router(daily_tasks.router)
app.include_router(tasks.router)
