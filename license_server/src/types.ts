export type LicenceStatus = "active" | "suspended" | "revoked";
export type EntitlementStatus = LicenceStatus | "device_mismatch" | "invalid";

export interface Env {
  DB: D1Database;
  PRODUCT_ID: string;
  SIGNING_KEY_ID: string;
  MINIMUM_SUPPORTED_APP_VERSION: string;
  LICENSE_SIGNING_PRIVATE_JWK: string;
  ACTIVATION_CODE_PEPPER: string;
  ADMIN_API_TOKEN: string;
}

export interface LicenceRow {
  id: string;
  public_id: string;
  product_id: string;
  activation_code_lookup: string;
  status: LicenceStatus;
  lifetime: number;
  max_active_devices: number;
  created_at: string;
  updated_at: string;
  token_version: number;
  support_note: string | null;
  status_reason: string | null;
}

export interface DeviceActivationRow {
  id: string;
  licence_id: string;
  device_hash: string;
  first_activation_at: string;
  last_successful_validation_at: string;
  active: number;
  transfer_or_revoked_at: string | null;
  application_version: string;
}

export interface SignedEntitlementClaims {
  alg: "ES256";
  token_id: string;
  licence_id: string;
  product_id: string;
  device_hash: string;
  status: EntitlementStatus;
  issued_at: string;
  server_validated_at: string;
  offline_valid_until: string;
  minimum_app_version: string;
  token_version: number;
  request_nonce: string;
  signing_key_id: string;
  critical: string[];
}

export interface SignedEnvelope {
  payload: string;
  signature: string;
  key_id: string;
}
