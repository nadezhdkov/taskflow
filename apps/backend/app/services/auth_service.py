import uuid
from datetime import datetime, timezone

from fastapi import HTTPException
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.security import (
    create_access_token,
    generate_refresh_token,
    hash_password,
    hash_refresh_token,
    verify_password,
)
from app.models.oauth_account import OAuthAccount
from app.models.refresh_token import RefreshToken
from app.models.user import User
from app.repositories import oauth_account_repository, refresh_token_repository, user_repository
from app.schemas.auth import RegisterRequest, TokenResponse, UserRead


async def _issue_token_pair(db: AsyncSession, user: User, family_id: uuid.UUID) -> TokenResponse:
    access_token, expires_in = create_access_token(user.id)
    raw_refresh, refresh_hash, expires_at = generate_refresh_token()
    await refresh_token_repository.create(
        db,
        RefreshToken(user_id=user.id, family_id=family_id, token_hash=refresh_hash, expires_at=expires_at),
    )
    return TokenResponse(
        access_token=access_token,
        expires_in=expires_in,
        refresh_token=raw_refresh,
        user=UserRead.model_validate(user),
    )


async def register(db: AsyncSession, payload: RegisterRequest) -> TokenResponse:
    existing = await user_repository.get_by_email(db, payload.email)
    if existing is not None:
        raise HTTPException(status_code=409, detail="E-mail já cadastrado")
    user = User(email=payload.email, password_hash=hash_password(payload.password), name=payload.name)
    user = await user_repository.create(db, user)
    return await _issue_token_pair(db, user, family_id=uuid.uuid4())


async def authenticate(db: AsyncSession, email: str, password: str) -> TokenResponse:
    user = await user_repository.get_by_email(db, email)
    if user is None or user.password_hash is None or not verify_password(password, user.password_hash):
        raise HTTPException(status_code=401, detail="Credenciais inválidas")
    return await _issue_token_pair(db, user, family_id=uuid.uuid4())


async def refresh(db: AsyncSession, raw_refresh_token: str) -> TokenResponse:
    token_hash = hash_refresh_token(raw_refresh_token)
    token = await refresh_token_repository.get_by_hash(db, token_hash)
    if token is None:
        raise HTTPException(status_code=401, detail="Sessão inválida")
    now = datetime.now(timezone.utc)
    if token.revoked_at is not None or token.expires_at < now:
        # Reuse of an already-rotated (or expired) refresh token is a strong
        # signal it was stolen — revoke the whole family so every device on
        # that login chain is forced to authenticate again.
        await refresh_token_repository.revoke_family(db, token.family_id, now)
        raise HTTPException(status_code=401, detail="Sessão inválida")
    user = await user_repository.get_by_id(db, token.user_id)
    if user is None:
        raise HTTPException(status_code=401, detail="Sessão inválida")
    await refresh_token_repository.revoke(db, token, now)
    return await _issue_token_pair(db, user, family_id=token.family_id)


async def logout(db: AsyncSession, raw_refresh_token: str | None) -> None:
    if not raw_refresh_token:
        return
    token_hash = hash_refresh_token(raw_refresh_token)
    token = await refresh_token_repository.get_by_hash(db, token_hash)
    if token is None or token.revoked_at is not None:
        return
    await refresh_token_repository.revoke_family(db, token.family_id, datetime.now(timezone.utc))


async def oauth_login(
    db: AsyncSession, *, provider: str, provider_account_id: str, email: str, name: str
) -> TokenResponse:
    account = await oauth_account_repository.get_by_provider(db, provider, provider_account_id)
    if account is not None:
        user = await user_repository.get_by_id(db, account.user_id)
        if user is None:
            raise HTTPException(status_code=401, detail="Conta inválida")
    else:
        user = await user_repository.get_by_email(db, email)
        if user is None:
            user = User(email=email, password_hash=None, name=name)
            user = await user_repository.create(db, user)
        await oauth_account_repository.create(
            db, OAuthAccount(user_id=user.id, provider=provider, provider_account_id=provider_account_id)
        )
    return await _issue_token_pair(db, user, family_id=uuid.uuid4())
