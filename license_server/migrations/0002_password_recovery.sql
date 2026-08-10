PRAGMA foreign_keys = ON;

CREATE TABLE password_recovery_requests (
  request_id TEXT PRIMARY KEY NOT NULL,
  support_reference TEXT NOT NULL UNIQUE,
  licence_id TEXT NOT NULL REFERENCES licences(id) ON DELETE RESTRICT,
  device_hash TEXT NOT NULL CHECK (length(device_hash) = 64),
  username_binding TEXT NOT NULL CHECK (length(username_binding) = 43),
  request_nonce TEXT NOT NULL CHECK (length(request_nonce) = 43),
  licence_token_version INTEGER NOT NULL CHECK (licence_token_version > 0),
  application_version TEXT NOT NULL,
  state TEXT NOT NULL CHECK (
    state IN ('pending', 'authorized', 'consumed', 'cancelled', 'expired')
  ),
  created_at TEXT NOT NULL,
  request_expires_at TEXT NOT NULL,
  authorization_code_hmac TEXT,
  authorized_at TEXT,
  authorization_expires_at TEXT,
  failed_code_attempts INTEGER NOT NULL DEFAULT 0 CHECK (
    failed_code_attempts BETWEEN 0 AND 5
  ),
  consumed_at TEXT,
  cancelled_at TEXT,
  administrator_identifier TEXT,
  support_reason TEXT,
  UNIQUE (licence_id, request_nonce)
);

CREATE INDEX password_recovery_licence_created_idx
  ON password_recovery_requests(licence_id, created_at DESC);

CREATE INDEX password_recovery_state_expiry_idx
  ON password_recovery_requests(state, request_expires_at);
