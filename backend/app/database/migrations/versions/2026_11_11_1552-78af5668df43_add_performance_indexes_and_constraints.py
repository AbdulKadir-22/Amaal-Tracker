"""add_performance_indexes_and_constraints

Revision ID: 78af5668df43
Revises: 002_add_profile_fields
Create Date: 2026-11-11 15:52:09.073730+00:00

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = '78af5668df43'
down_revision: Union[str, None] = '002_add_profile_fields'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    # 1. Composite index on (email, purpose, created_at DESC) for latest OTP queries
    op.create_index(
        'ix_otp_tokens_email_purpose_created_at',
        'otp_tokens',
        ['email', 'purpose', sa.text('created_at DESC')],
        unique=False
    )

    # 2. Highly-selective partial index for active, unexpired, unused OTP tokens
    op.create_index(
        'ix_otp_tokens_active_lookup',
        'otp_tokens',
        ['email', 'purpose', sa.text('created_at DESC')],
        unique=False,
        postgresql_where=sa.text('is_used = false')
    )


def downgrade() -> None:
    op.drop_index('ix_otp_tokens_active_lookup', table_name='otp_tokens')
    op.drop_index('ix_otp_tokens_email_purpose_created_at', table_name='otp_tokens')
