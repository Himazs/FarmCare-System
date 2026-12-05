-- Standalone web adapter. Apply alongside FarmCare-Cloudflare-Database.sql.
-- Individual records avoid the D1 limit for a single growing state document.
CREATE TABLE IF NOT EXISTS farmcare_revision (
  id INTEGER PRIMARY KEY CHECK(id=1), version INTEGER NOT NULL DEFAULT 0,
  operation_key TEXT NOT NULL DEFAULT ''
);
INSERT OR IGNORE INTO farmcare_revision(id) VALUES(1);
CREATE TABLE IF NOT EXISTS farmcare_records (
  kind TEXT NOT NULL, id TEXT NOT NULL, position INTEGER NOT NULL,
  data TEXT NOT NULL CHECK(json_valid(data)), PRIMARY KEY(kind,id)
);
CREATE TABLE IF NOT EXISTS farmcare_access_sessions (
  token_hash TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES users(id),
  account_hash TEXT NOT NULL, created_at INTEGER NOT NULL,
  last_seen INTEGER NOT NULL, expires_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS farmcare_access_expiry ON farmcare_access_sessions(expires_at);
CREATE TABLE IF NOT EXISTS farmcare_login_throttle (
  key TEXT PRIMARY KEY, attempts INTEGER NOT NULL, started_at INTEGER NOT NULL
);
