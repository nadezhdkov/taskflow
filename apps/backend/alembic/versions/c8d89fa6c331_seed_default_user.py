"""seed default user

Revision ID: c8d89fa6c331
Revises: 7d110686ce63
Create Date: 2026-08-04 01:08:54.597225

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'c8d89fa6c331'
down_revision: Union[str, Sequence[str], None] = '7d110686ce63'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


DEFAULT_USER_ID = "00000000-0000-0000-0000-000000000001"


def upgrade() -> None:
    """Upgrade schema."""
    op.execute(
        sa.text(
            """
            INSERT INTO users (id, email, password_hash, name, created_at, updated_at)
            VALUES (CAST(:id AS UUID), 'local@taskflow.dev', 'unused-mvp-placeholder', 'TaskFlow', now(), now())
            ON CONFLICT (id) DO NOTHING
            """
        ).bindparams(id=DEFAULT_USER_ID)
    )


def downgrade() -> None:
    """Downgrade schema."""
    op.execute(sa.text("DELETE FROM users WHERE id = CAST(:id AS UUID)").bindparams(id=DEFAULT_USER_ID))
