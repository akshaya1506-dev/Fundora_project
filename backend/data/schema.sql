-- Fundora Relational Database Schema
-- Compatible with SQLite 3 / PostgreSQL (minor type tweaks if needed)

CREATE TABLE IF NOT EXISTS users (
    id              TEXT PRIMARY KEY,
    full_name       TEXT NOT NULL,
    email           TEXT NOT NULL UNIQUE,
    community_name  TEXT NOT NULL,
    role            TEXT NOT NULL DEFAULT 'member' CHECK (role IN ('admin', 'member')),
    password_salt   TEXT NOT NULL,
    password_hash   TEXT NOT NULL,
    created_at      TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS funds (
    id              TEXT PRIMARY KEY,
    name            TEXT NOT NULL,
    description     TEXT NOT NULL,
    category        TEXT NOT NULL,
    target_cents    INTEGER NOT NULL CHECK (target_cents > 0),
    collected_cents INTEGER NOT NULL DEFAULT 0,
    expenses_cents  INTEGER NOT NULL DEFAULT 0,
    balance_cents   INTEGER NOT NULL DEFAULT 0,
    member_count    INTEGER NOT NULL DEFAULT 1,
    is_archived     INTEGER NOT NULL DEFAULT 0,
    created_at      TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS contributions (
    id                TEXT PRIMARY KEY,
    fund_id           TEXT NOT NULL,
    contributor_name  TEXT NOT NULL,
    contributor_email TEXT NOT NULL,
    amount_cents      INTEGER NOT NULL CHECK (amount_cents > 0),
    category          TEXT NOT NULL,
    payment_method    TEXT NOT NULL,
    payment_reference TEXT NOT NULL,
    note              TEXT,
    date              TEXT NOT NULL,
    prev_hash         TEXT NOT NULL,
    entry_hash        TEXT NOT NULL,
    status            TEXT NOT NULL DEFAULT 'verified' CHECK (status IN ('verified', 'pending', 'flagged')),
    FOREIGN KEY (fund_id) REFERENCES funds(id)
);

CREATE TABLE IF NOT EXISTS expenses (
    id                TEXT PRIMARY KEY,
    fund_id           TEXT NOT NULL,
    title             TEXT NOT NULL,
    submitted_by      TEXT NOT NULL,
    vendor_name       TEXT NOT NULL,
    amount_cents      INTEGER NOT NULL CHECK (amount_cents > 0),
    category          TEXT NOT NULL,
    description       TEXT,
    receipt_ref       TEXT NOT NULL,
    receipt_file_name TEXT,
    date              TEXT NOT NULL,
    prev_hash         TEXT NOT NULL,
    entry_hash        TEXT NOT NULL,
    status            TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('verified', 'pending', 'flagged')),
    FOREIGN KEY (fund_id) REFERENCES funds(id)
);

CREATE TABLE IF NOT EXISTS transactions (
    id          TEXT PRIMARY KEY,
    fund_id     TEXT NOT NULL,
    tx_type     TEXT NOT NULL CHECK (tx_type IN ('contribution', 'expense')),
    title       TEXT NOT NULL,
    category    TEXT NOT NULL,
    actor_name  TEXT NOT NULL,
    amount_cents INTEGER NOT NULL,
    reference   TEXT NOT NULL,
    date        TEXT NOT NULL,
    prev_hash   TEXT NOT NULL,
    entry_hash  TEXT NOT NULL,
    status      TEXT NOT NULL,
    FOREIGN KEY (fund_id) REFERENCES funds(id)
);

CREATE TABLE IF NOT EXISTS notifications (
    id          TEXT PRIMARY KEY,
    category    TEXT NOT NULL CHECK (category IN ('contribution', 'expense', 'fund_update', 'announcement')),
    title       TEXT NOT NULL,
    message     TEXT NOT NULL,
    is_read     INTEGER NOT NULL DEFAULT 0,
    created_at  TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_contributions_fund ON contributions(fund_id);
CREATE INDEX IF NOT EXISTS idx_expenses_fund ON expenses(fund_id);
CREATE INDEX IF NOT EXISTS idx_transactions_fund ON transactions(fund_id);
CREATE INDEX IF NOT EXISTS idx_transactions_type ON transactions(tx_type);
CREATE INDEX IF NOT EXISTS idx_notifications_read ON notifications(is_read);
