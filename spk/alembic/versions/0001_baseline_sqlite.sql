-- Та же базовая схема для локального режима SQLite (DB_URL=sqlite://...).
-- Отличия от PostgreSQL: INTEGER PRIMARY KEY AUTOINCREMENT вместо IDENTITY, JSON вместо JSONB,
-- нет последовательности documents_seq (номер правки — MAX(seq) + 1 в documents_repo).
-- Время — UTC, строкой ISO 8601.

CREATE TABLE users (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    yandex_id       TEXT UNIQUE,
    username        TEXT NOT NULL UNIQUE,
    email           TEXT NOT NULL DEFAULT '',
    display_name    TEXT NOT NULL DEFAULT '',
    role            TEXT,
    status          TEXT NOT NULL DEFAULT 'created'
                    CHECK (status IN ('created', 'active', 'blocked')),
    is_local_admin  INTEGER NOT NULL DEFAULT 0,
    password_hash   TEXT,
    created_at      TEXT NOT NULL,
    last_login_at   TEXT
);

CREATE TABLE sessions (
    id                INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id           INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_hash        TEXT NOT NULL UNIQUE,
    csrf_token        TEXT NOT NULL,
    created_at        TEXT NOT NULL,
    last_activity_at  TEXT NOT NULL,
    ip                TEXT NOT NULL DEFAULT '',
    user_agent        TEXT NOT NULL DEFAULT ''
);

CREATE INDEX idx_sessions_user ON sessions(user_id);

CREATE TABLE audit_log (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    at              TEXT NOT NULL,
    actor_user_id   INTEGER,
    actor           TEXT NOT NULL DEFAULT '',
    ip              TEXT NOT NULL DEFAULT '',
    action          TEXT NOT NULL,
    target          TEXT NOT NULL DEFAULT '',
    old_value       TEXT,
    new_value       TEXT
);

CREATE INDEX idx_audit_action_ip_at ON audit_log(action, ip, at);

CREATE TABLE settings (
    key             TEXT PRIMARY KEY,
    value           TEXT NOT NULL,
    is_secret       INTEGER NOT NULL DEFAULT 0,
    updated_at      TEXT NOT NULL,
    updated_by      TEXT
);

CREATE TABLE app_keys (
    name            TEXT PRIMARY KEY,
    value           TEXT NOT NULL,
    created_at      TEXT NOT NULL
);

CREATE TABLE documents (
    collection      TEXT NOT NULL,
    doc_id          TEXT NOT NULL,
    data            JSON,
    deleted         BOOLEAN NOT NULL DEFAULT FALSE,
    seq             BIGINT NOT NULL,
    version         INTEGER NOT NULL DEFAULT 1,
    updated_at      TEXT NOT NULL,
    updated_by      TEXT NOT NULL DEFAULT '',
    PRIMARY KEY (collection, doc_id)
);

CREATE INDEX idx_documents_seq ON documents(seq);
