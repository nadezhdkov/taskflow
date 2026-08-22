from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.oauth_account import OAuthAccount


async def get_by_provider(db: AsyncSession, provider: str, provider_account_id: str) -> OAuthAccount | None:
    result = await db.execute(
        select(OAuthAccount).where(
            OAuthAccount.provider == provider,
            OAuthAccount.provider_account_id == provider_account_id,
        )
    )
    return result.scalars().first()


async def create(db: AsyncSession, account: OAuthAccount) -> OAuthAccount:
    db.add(account)
    await db.commit()
    await db.refresh(account)
    return account
