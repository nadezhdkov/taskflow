"""collaboration: board members, invites, assignee, real comment author

Revision ID: 6730b8b5f620
Revises: 3ef8ac50db52
Create Date: 2026-08-20 23:05:11.465368

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql


# revision identifiers, used by Alembic.
revision: str = '6730b8b5f620'
down_revision: Union[str, Sequence[str], None] = '3ef8ac50db52'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None

board_role_enum = postgresql.ENUM('viewer', 'editor', 'owner', name='board_role')
invite_status_enum = postgresql.ENUM('pending', 'accepted', 'declined', name='invite_status')


def upgrade() -> None:
    """Upgrade schema."""
    bind = op.get_bind()
    # Os dois tipos ENUM do Postgres são compartilhados por duas tabelas
    # nesta mesma migração — precisam ser criados uma única vez aqui e
    # referenciados com create_type=False abaixo, senão o autogenerate
    # tentaria "CREATE TYPE board_role" duas vezes e a segunda falharia.
    board_role_enum.create(bind, checkfirst=True)
    invite_status_enum.create(bind, checkfirst=True)

    op.create_table(
        'board_invites',
        sa.Column('id', sa.UUID(), nullable=False),
        sa.Column('board_id', sa.UUID(), nullable=False),
        sa.Column('user_id', sa.UUID(), nullable=False),
        sa.Column('role', postgresql.ENUM('viewer', 'editor', 'owner', name='board_role', create_type=False), nullable=False),
        sa.Column('invited_by_id', sa.UUID(), nullable=False),
        sa.Column('status', postgresql.ENUM('pending', 'accepted', 'declined', name='invite_status', create_type=False), nullable=False),
        sa.Column('created_at', sa.DateTime(timezone=True), server_default=sa.text('now()'), nullable=False),
        sa.Column('responded_at', sa.DateTime(timezone=True), nullable=True),
        sa.ForeignKeyConstraint(['board_id'], ['boards.id'], ondelete='CASCADE'),
        sa.ForeignKeyConstraint(['invited_by_id'], ['users.id'], ondelete='CASCADE'),
        sa.ForeignKeyConstraint(['user_id'], ['users.id'], ondelete='CASCADE'),
        sa.PrimaryKeyConstraint('id'),
    )
    op.create_index(op.f('ix_board_invites_board_id'), 'board_invites', ['board_id'], unique=False)
    op.create_index(op.f('ix_board_invites_user_id'), 'board_invites', ['user_id'], unique=False)

    op.create_table(
        'board_members',
        sa.Column('id', sa.UUID(), nullable=False),
        sa.Column('board_id', sa.UUID(), nullable=False),
        sa.Column('user_id', sa.UUID(), nullable=False),
        sa.Column('role', postgresql.ENUM('viewer', 'editor', 'owner', name='board_role', create_type=False), nullable=False),
        sa.Column('created_at', sa.DateTime(timezone=True), server_default=sa.text('now()'), nullable=False),
        sa.ForeignKeyConstraint(['board_id'], ['boards.id'], ondelete='CASCADE'),
        sa.ForeignKeyConstraint(['user_id'], ['users.id'], ondelete='CASCADE'),
        sa.PrimaryKeyConstraint('id'),
        sa.UniqueConstraint('board_id', 'user_id'),
    )
    op.create_index(op.f('ix_board_members_board_id'), 'board_members', ['board_id'], unique=False)
    op.create_index(op.f('ix_board_members_user_id'), 'board_members', ['user_id'], unique=False)

    # Backfill: o dono atual de cada board vira membro "owner".
    op.execute(
        """
        INSERT INTO board_members (id, board_id, user_id, role, created_at)
        SELECT gen_random_uuid(), id, owner_id, 'owner', now() FROM boards
        """
    )

    # tasks.user_id -> tasks.created_by_id (rename preserva os dados; o nome
    # antigo da FK/index não importa para o Postgres).
    op.alter_column('tasks', 'user_id', new_column_name='created_by_id')
    op.add_column('tasks', sa.Column('assignee_id', sa.UUID(), nullable=True))
    op.create_foreign_key(None, 'tasks', 'users', ['assignee_id'], ['id'], ondelete='SET NULL')

    # comments.author_name (string livre) -> comments.author_id (FK real).
    # Backfill de melhor esforço para dados de dev existentes: atribui ao
    # dono do board da tarefa do comentário.
    op.add_column('comments', sa.Column('author_id', sa.UUID(), nullable=True))
    op.execute(
        """
        UPDATE comments SET author_id = b.owner_id
        FROM tasks t JOIN boards b ON b.id = t.board_id
        WHERE t.id = comments.task_id
        """
    )
    op.alter_column('comments', 'author_id', nullable=False)
    op.create_index(op.f('ix_comments_author_id'), 'comments', ['author_id'], unique=False)
    op.create_foreign_key(None, 'comments', 'users', ['author_id'], ['id'], ondelete='CASCADE')
    op.drop_column('comments', 'author_name')


def downgrade() -> None:
    """Downgrade schema."""
    op.add_column('comments', sa.Column('author_name', sa.VARCHAR(length=120), nullable=False, server_default='TaskFlow'))
    op.drop_constraint(op.f('comments_author_id_fkey'), 'comments', type_='foreignkey')
    op.drop_index(op.f('ix_comments_author_id'), table_name='comments')
    op.drop_column('comments', 'author_id')

    op.drop_constraint(op.f('tasks_assignee_id_fkey'), 'tasks', type_='foreignkey')
    op.drop_column('tasks', 'assignee_id')
    op.alter_column('tasks', 'created_by_id', new_column_name='user_id')

    op.drop_index(op.f('ix_board_members_user_id'), table_name='board_members')
    op.drop_index(op.f('ix_board_members_board_id'), table_name='board_members')
    op.drop_table('board_members')
    op.drop_index(op.f('ix_board_invites_user_id'), table_name='board_invites')
    op.drop_index(op.f('ix_board_invites_board_id'), table_name='board_invites')
    op.drop_table('board_invites')

    bind = op.get_bind()
    invite_status_enum.drop(bind, checkfirst=True)
    board_role_enum.drop(bind, checkfirst=True)
