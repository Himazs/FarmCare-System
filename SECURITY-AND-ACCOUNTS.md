# Security and account maintenance

## Credentials are intentionally omitted

The running shop uses owner Himazs and cashier Mohammed. Their real passwords,
password hashes/salts and sessions are not in this ZIP. Source comments/test
fixtures contain only demonstration credentials used by automated tests.
The prebuilt Worker reads credential records from D1 users; it does not contain
the earlier runtime FARMCARE_ACCOUNTS configuration used by the legacy Sites app.

## Authentication controls

- PBKDF2-SHA256, 100,000 iterations for prepared staff accounts, random 32-byte
  salts and 32-byte password hashes stored as hexadecimal.
- Random 32-byte session token; only a SHA-256 digest is stored in D1.
- __Host-farmcare-staff cookie: Path=/, Secure, HttpOnly, SameSite=Strict.
- 12-hour maximum session and 30-minute idle expiry.
- Five bad account passwords cause a 15-minute account lock; the standalone
  adapter also limits attempts per IP to 20 per 15-minute window.
- Session checks reject disabled users and password-hash changes.
- Authenticated endpoints enforce staff permissions on the server.
- POST Origin checking, no-store responses, frame blocking, restricted browser
  permissions and nonce-based scripts. No financial/customer data is exposed
  through anonymous state/backup access.

These controls do not replace protection of the shop laptop, Cloudflare account,
private backups and shared-account workflow. Do not place API secrets in browser
code. Do not add wildcard CORS or bypass authentication to solve setup issues.

## New-installation account generator

Run `python Tools/prepare-staff.py` from the package root in a private folder.
It prompts locally for usernames, passwords and password confirmation. It writes
staff-activation.secret.sql using only salted password hashes; plaintext passwords
are not saved. The generator makes no network calls and does not submit SQL.
Review the two usernames/roles and submit the generated SQL yourself only to the
intended database. Restrict access to the generated file and keep it out of Git.
It uses INSERT OR IGNORE and does not overwrite/reset existing usernames.

## Changing an existing password or role

There is no self-service account-management page yet. Use a reviewed maintenance
procedure with a developer: verify the exact account, generate a fresh random
salt/hash, update only the intended users row and revoke its access sessions.
Existing sessions are also rejected on password-hash mismatch. Role changes
take effect from the current joined user record, but explicitly revoke sessions
as part of an authorized account-change process. A lost password cannot be
retrieved from its hash. Do not weaken hashing or publish a reset endpoint.

## Future SMS integration

The provider API credential must be configured as a server-side secret, never
in client.tsx, system.tsx, an inline script or the public ZIP. Approval of the
sender identity, actual delivery, retries, duplicate-send handling and privacy
of phone numbers remain implementation work. The checkbox/draft queue alone
does not send messages.
