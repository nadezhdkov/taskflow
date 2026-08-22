import uuid
from datetime import datetime

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.refresh_token import RefreshToken


async def get_by_hash(db: AsyncSession, token_hash: str) -> RefreshToken | None:
    result = await db.execute(select(RefreshToken).where(RefreshToken.token_hash == token_hash))
    return result.scalars().first()


async def create(db: AsyncSession, token: RefreshToken) -> RefreshToken:
    db.add(token)
    await db.commit()
    await db.refresh(token)
    return token


async def revoke(db: AsyncSession, token: RefreshToken, revoked_at: datetime) -> None:
    token.revoked_at = revoked_at
    await db.commit()


async def revoke_family(db: AsyncSession, family_id: uuid.UUID, revoked_at: datetime) -> None:
    result = await db.execute(
        select(RefreshToken).where(RefreshToken.family_id == family_id, RefreshToken.revoked_at.is_(None))
    )
    for token in result.scalars().all():
        token.revoked_at = revoked_at
    await db.commit()
