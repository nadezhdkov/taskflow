from typing import Generic, Literal, TypeVar

from pydantic import BaseModel

T = TypeVar("T")


class Page(BaseModel, Generic[T]):
    items: list[T]
    total: int
    page: int
    page_size: int


TaskSortField = Literal["created_at", "due_date", "position", "priority"]
SortDir = Literal["asc", "desc"]
