import enum
import uuid
from datetime import date, datetime

from sqlalchemy import Date, DateTime, Enum, Float, ForeignKey, String, Text, func
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.db import Base
from app.models.label import task_labels
from app.models.user import User


class Priority(str, enum.Enum):
    baixa = "baixa"
    normal = "normal"
    alta = "alta"
    urgente = "urgente"


class Task(Base):
    __tablename__ = "tasks"

    id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    title: Mapped[str] = mapped_column(String(200))
    # Guarda o Delta JSON do editor de texto rico (flutter_quill) — sem
    # limite de tamanho fixo, por isso Text em vez de String(n).
    description: Mapped[str | None] = mapped_column(Text, nullable=True)
    priority: Mapped[Priority] = mapped_column(Enum(Priority, name="task_priority"), default=Priority.normal)
    due_date: Mapped[date | None] = mapped_column(Date, nullable=True, index=True)
    banner_image_url: Mapped[str | None] = mapped_column(String(500), nullable=True)

    board_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), ForeignKey("boards.id", ondelete="CASCADE"), index=True
    )
    column_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), ForeignKey("columns.id", ondelete="CASCADE"), index=True
    )
    position: Mapped[float] = mapped_column(Float)
    created_by_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE")
    )
    assignee_id: Mapped[uuid.UUID | None] = mapped_column(
        UUID(as_uuid=True), ForeignKey("users.id", ondelete="SET NULL"), nullable=True
    )

    completed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)

    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), onupdate=func.now()
    )

    column: Mapped["Column"] = relationship(back_populates="tasks")
    assignee: Mapped["User | None"] = relationship(foreign_keys=[assignee_id], lazy="selectin")
    # lazy="selectin": TaskRead always serializes these, and lazy (default)
    # loading would raise MissingGreenlet if touched outside an awaited
    # query in this async engine — eager-load them on every Task fetch.
    labels: Mapped[list["Label"]] = relationship(
        secondary=task_labels, back_populates="tasks", lazy="selectin"
    )
    checklists: Mapped[list["Checklist"]] = relationship(
        back_populates="task", cascade="all, delete-orphan", order_by="Checklist.position", lazy="selectin"
    )
    comments: Mapped[list["Comment"]] = relationship(
        back_populates="task", cascade="all, delete-orphan", order_by="Comment.created_at", lazy="selectin"
    )
