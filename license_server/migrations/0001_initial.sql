PRAGMA foreign_keys = ON;

CREATE TABLE licences (
  id TEXT PRIMARY KEY NOT NULL,
  public_id TEXT NOT NULL UNIQUE,
  product_id TEXT NOT NULL,
  activation_code_lookup TEXT NOT NULL UNIQUE,
  status TEXT NOT NULL CHECK (status IN ('active', 'suspended', 'revoked')),
  lifetime INTEGER NOT NULL DEFAULT 1 CHECK (lifetime = 1),
  max_active_devices INTEGER NOT NULL DEFAULT 1 CHECK (max_active_devices = 1),
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  token_version INTEGER NOT NULL DEFAULT 1 CHECK (token_version > 0),
  support_note TEXT,
  status_reason TEXT
);

CREATE INDEX licences_product_status_idx ON licences(product_id, status);
CREATE INDEX licences_created_idx ON licences(created_at DESC, id DESC);

CREATE TABLE device_activations (
  id TEXT PRIMARY KEY NOT NULL,
  licence_id TEXT NOT NULL REFERENCES licences(id) ON DELETE RESTRICT,
  device_hash TEXT NOT NULL,
  first_activation_at TEXT NOT NULL,
  last_successful_validation_at TEXT NOT NULL,
  active INTEGER NOT NULL DEFAULT 1 CHECK (active IN (0, 1)),
  transfer_or_revoked_at TEXT,
  application_version TEXT NOT NULL,
  UNIQUE (licence_id, device_hash)
);

CREATE UNIQUE INDEX one_active_device_per_licence_idx
  ON device_activations(licence_id) WHERE active = 1;
CREATE INDEX device_activation_hash_idx ON device_activations(device_hash);

CREATE TABLE administrative_audit_events (
  id TEXT PRIMARY KEY NOT NULL,
  licence_id TEXT REFERENCES licences(id) ON DELETE RESTRICT,
  action TEXT NOT NULL,
  previous_status TEXT,
  new_status TEXT,
  event_time TEXT NOT NULL,
  reason TEXT,
  administrator_identifier TEXT
);

CREATE INDEX admin_audit_licence_time_idx
  ON administrative_audit_events(licence_id, event_time DESC);
CREATE INDEX admin_audit_time_idx ON administrative_audit_events(event_time DESC);

CREATE TABLE request_rate_limits (
  rate_key TEXT PRIMARY KEY NOT NULL,
  window_started_at INTEGER NOT NULL,
  request_count INTEGER NOT NULL CHECK (request_count >= 0)
);
