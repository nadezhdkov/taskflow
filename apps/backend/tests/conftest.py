import asyncio
import uuid
from collections.abc import AsyncGenerator

import pytest
from httpx import AsyncClient, ASGITransport
from sqlalchemy.ext.asyncio import create_async_engine

from app.api.deps import get_current_user_id, get_db_session
from app.core.config import get_settings
from app.core.db import Base
from app.main import app

TEST_DATABASE_URL = get_settings().database_url.rsplit("/", 1)[0] + "/taskflow_test"


@pytest.fixture(scope="session", autouse=True)
def _create_test_database() -> None:
    admin_url = get_settings().database_url

    async def _setup() -> None:
        import asyncpg

        dsn = admin_url.replace("postgresql+asyncpg://", "postgresql://")
        conn = await asyncpg.connect(dsn)
        try:
            await conn.execute("DROP DATABASE IF EXISTS taskflow_test")
            await conn.execute("CREATE DATABASE taskflow_test")
        finally:
            await conn.close()

    asyncio.run(_setup())

    engine = create_async_engine(TEST_DATABASE_URL)

    async def _create_schema() -> None:
        async with engine.begin() as conn:
            await conn.run_sync(Base.metadata.create_all)
        await engine.dispose()

    asyncio.run(_create_schema())


@pytest.fixture
async def db_session() -> AsyncGenerator:
    from sqlalchemy import text
    from sqlalchemy.ext.asyncio import async_sessionmaker

    test_engine = create_async_engine(TEST_DATABASE_URL)
    maker = async_sessionmaker(test_engine, expire_on_commit=False)

    async with maker() as session:
        # Isolate each test: wipe rows (except the seeded user) instead of
        # recreating the schema, which would be far slower per test.
        await session.execute(
            text(
                "TRUNCATE TABLE tasks, columns, boards, labels, task_labels, checklists, "
                "checklist_items, comments, refresh_tokens, oauth_accounts, users, "
                "board_members, board_invites "
                "RESTART IDENTITY CASCADE"
            )
        )
        await session.commit()
        yield session

    await test_engine.dispose()


@pytest.fixture
async def client(db_session, seeded_user_id) -> AsyncGenerator[AsyncClient, None]:
    async def _override_get_db_session():
        yield db_session

    app.dependency_overrides[get_db_session] = _override_get_db_session
    # Most existing tests predate real auth and don't authenticate — keep
    # them working unauthenticated by pinning them to the seeded user, the
    # same stand-in the whole app used before JWT-backed auth existed.
    app.dependency_overrides[get_current_user_id] = lambda: seeded_user_id

    async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test") as ac:
        yield ac

    app.dependency_overrides.clear()


@pytest.fixture
async def authed_client(db_session) -> AsyncGenerator[AsyncClient, None]:
    """Cliente sem override de `get_current_user_id` — usado pelos testes de
    auth, que precisam exercitar o fluxo real de login/JWT/refresh."""

    async def _override_get_db_session():
        yield db_session

    app.dependency_overrides[get_db_session] = _override_get_db_session

    async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test") as ac:
        yield ac

    app.dependency_overrides.clear()


@pytest.fixture
async def seeded_user_id(db_session) -> uuid.UUID:
    from app.models.user import User

    settings = get_settings()
    user = await db_session.get(User, settings.default_user_id)
    if user is None:
        user = User(
            id=settings.default_user_id,
            email="local@taskflow.dev",
            password_hash="unused",
            name="TaskFlow",
        )
        db_session.add(user)
        await db_session.commit()
    return settings.default_user_id


@pytest.fixture
async def second_user_id(db_session) -> uuid.UUID:
    """Um segundo usuário, distinto do seeded_user_id — usado nos testes de
    colaboração para simular convite/aceite entre contas diferentes."""
    from app.models.user import User

    user_id = uuid.uuid4()
    db_session.add(User(id=user_id, email="colleague@taskflow.dev", password_hash="unused", name="Colleague"))
    await db_session.commit()
    return user_id
