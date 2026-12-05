# Deployment and rebuild guide

## 1. Which application is which?

The primary deployment in this pack is the standalone Worker at
https://farmcare-system.hello-farmcare.workers.dev/. It serves React directly
and uses staff accounts in D1. The original ChatGPT Sites/Vinext application
also appears in Source for completeness. Its root build/dev scripts target
the legacy Sites workflow and retain ChatGPT identity handling. They are not
the standalone build command. Do not replace the standalone entry point with
the legacy root Worker and expect independent staff login to work.

## 2. Prerequisites and installation

Use a supported Node.js runtime compatible with package.json. The handover was
built and tested with Node 24.7.0 and pnpm 11.25.0. Node's TypeScript stripping
and node:sqlite are used by the tests. Python 3 is only needed for the optional
offline staff-activation generator. No dependencies are bundled in this ZIP.

Open a terminal in Source. With Corepack available:

```
corepack pnpm install --frozen-lockfile
node standalone/build.mjs
node node_modules/typescript/bin/tsc --noEmit
node --experimental-strip-types --test tests/engine.test.ts tests/staff-auth.test.ts tests/standalone.test.ts
```

If Corepack is not installed, install pnpm 11.25.0 through your normal trusted
Node package-management process and run `pnpm install --frozen-lockfile`.
Do not discard the lockfile or upgrade dependencies as part of a recovery.
The legacy install:ci script uses Bash/Linux utilities and is not the recommended
direct Windows installation route for this standalone handover.

If Windows tooling attempts to write to an inaccessible default configuration
folder, assign project-owned writable paths, for example in PowerShell:

```
$env:COREPACK_HOME = Join-Path (Get-Location) '.toolcache/corepack'
$env:XDG_CONFIG_HOME = Join-Path (Get-Location) '.toolcache/config'
$env:WRANGLER_LOG_PATH = Join-Path (Get-Location) '.toolcache/logs'
$env:CLOUDFLARE_SEND_METRICS = 'false'
```

These settings address local tool locations; they do not grant Cloudflare access.
Use the standard authentication/approval process for your own Cloudflare account.

## 3. Build output and configuration

The standalone build emits Source/standalone/dist/worker.js and wrangler.json.
Deployment/ contains the already-built release supplied in this ZIP. Rebuilding
will produce an output based on the pinned source; tool/platform differences
can affect bytes, so validate behaviour as well as comparing file hashes.

The current configuration points to:

| Setting | Value |
| --- | --- |
| Account | 13846494c5fb171202b45b8e0037b4c6 |
| Worker | farmcare-system |
| D1 binding name | DB |
| D1 database name | farmcare-db |
| D1 database ID | 3dc424f2-6a67-4ac9-8a32-e12b78a8139e |
| Compatibility date | 2026-10-23 |
| Application release | 2026-10-24-r1 |
| Deployment observed active at handover | fa0a8c81 |

IDs are configuration, not secrets. For another account, create a separate
database and change account_id, database_id, database_name and Worker name.
The build currently writes the original identifiers in standalone/build.mjs:
update that source if targeting a new account, not only the emitted JSON.

## 4. Database setup

The existing shop database already has these schemas. For a NEW/TEST database,
apply Database/01-base-schema.sql, then Database/02-standalone-adapter.sql.
CREATE IF NOT EXISTS does not migrate incompatible existing table definitions.
Never drop populated tables to resolve a mismatch. Back up and review changes.

The first SQL file defines 28 tables. The adapter adds four tables. Only users
from the base schema plus the four adapter tables are used by the standalone
runtime. It does not yet post sales into the typed base sales/purchases tables.
See the technical handover and database dictionary.

For a local database, from Source:

```
pnpm exec wrangler d1 execute farmcare-db --local --config standalone/dist/wrangler.json --file standalone/base-schema.sql
pnpm exec wrangler d1 execute farmcare-db --local --config standalone/dist/wrangler.json --file standalone/schema.sql
```

`--local` addresses local test storage. Remote execution requires explicit
`--remote`, your authenticated account and carefully checked target IDs. Use
separate test and production databases. Do not point an experimental preview
at the live DB. Cloudflare dashboard D1 → Console accepts SQL only. It does not
accept worker.js, application TypeScript, the ZIP or JSON business backups.

## 5. Staff setup on a new installation

The archive contains no real account hashes. Use Tools/prepare-staff.py in a
private local folder. It prompts for the owner/cashier usernames and passwords,
confirms passwords and writes a `.secret.sql` activation file. Submit the SQL
yourself to the intended D1 database, then verify username, role and active=1.
The generator uses INSERT OR IGNORE, so it will not reset an existing password.
Keep the generated activation file private and out of source control.

## 6. Preview and deploy

```
pnpm exec wrangler dev --local --config standalone/dist/wrangler.json
```

An older local workerd may not support compatibility date 2026-10-23. The local
runtime supplied during handover supported dates only through 2026-05-22; for
a local compatibility check it was run with `--compatibility-date 2026-05-15`.
That does not prove identical behaviour under the production date. Resolve
runtime/version mismatches before changing a live compatibility date.

After testing against isolated storage, deployment to the intended account can
use your standard authenticated Wrangler workflow:

```
pnpm exec wrangler deploy --config standalone/dist/wrangler.json
```

Alternatively use the existing Worker's Edit code page and replace its complete
worker.js contents with the built JavaScript. Verify the complete pasted file,
release marker and zero editor problems before Deploy. Keep the DB binding.
The source contains no real passwords, so none should be added to the editor.
The embedded page blocks framing: Cloudflare's embedded preview can refuse to
display it. Verify the actual application URL in a separate browser tab.

## 7. Acceptance and rollback

Check HTTPS, login/logout for both roles, cashier redaction, stock receipt,
FEFO/expiry blocking, a sale, customer payment, returns, cheque settlement,
cash reconciliation, backup export and a deliberate concurrent-save conflict.
Use controlled disposable test data in isolated storage. Check saved records
and reports after refreshing, not only a success toast.

Save a business backup and record the previous Worker version before updates.
Code rollback does not roll back business data. Database recovery requires a
separately reviewed process and compatible schema. A previous Cloudflare Worker
deployment can be selected in its normal dashboard workflow; confirm its DB
compatibility first. Do not replace live data with the sample/demo workspace.
