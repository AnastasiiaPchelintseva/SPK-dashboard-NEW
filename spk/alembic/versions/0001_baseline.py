"""Базовая схема: пользователи, сессии, журнал, настройки, документы дашборда.

Revision ID: 0001
Revises:
Create Date: 2026-11-23
"""

from pathlib import Path

from alembic import op

revision = "0001"
down_revision = None
branch_labels = None
depends_on = None


def upgrade() -> None:
    # Мимо text(): двоеточия в комментариях не должны стать параметрами.
    # Локальный режим SQLite — своя копия схемы (0001_baseline_sqlite.sql).
    bind = op.get_bind()
    if bind.dialect.name == "sqlite":
        # sqlite3 выполняет по одному оператору за раз.
        sql = (Path(__file__).parent / "0001_baseline_sqlite.sql").read_text(encoding="utf-8")
        for statement in sql.split(";"):
            if statement.strip():
                bind.exec_driver_sql(statement)
        return
    bind.exec_driver_sql((Path(__file__).parent / "0001_baseline.sql").read_text(encoding="utf-8"))


def downgrade() -> None:
    raise NotImplementedError("откат схемы не предусмотрен: восстановление — из копии базы")
