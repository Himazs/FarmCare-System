# Technical handover

Source commit: `119642a3729fc132239ef2fa2330635a65e18c99`
Release marker: `2026-10-24-r1`
The source is a clean exported snapshot; Git history and remote credentials
are intentionally excluded. The local commit was created during handover;
remote synchronization of that new commit was not verified.

## Runtime path

Browser → Cloudflare Worker → staff-session authorization → D1 records.
The browser uses a bundled React interface; the Worker responds with HTML/CSS/JS
and authenticated JSON API responses. The standalone Worker has no required
ChatGPT identity header, Sites connector, R2 bucket, SMS provider or external
font request. It uses the existing DB binding. The original Sites implementation
is preserved separately in the same source tree.

## Important files

| File | Purpose |
| --- | --- |
| app/system.tsx | Full shared React UI, forms, cart, receipts, reports, demo, locking and backup download |
| app/globals.css | Layout, mobile breakpoints and print styles |
| lib/engine.ts | Business operations, FEFO stock, ledgers, returns, cash and audit |
| lib/permissions.ts | Cashier authorization and cost/profit/supplier redaction |
| lib/staff-auth.ts | Shared crypto/cookie helpers plus legacy Sites staff sessions |
| lib/demo.ts | In-memory sample business workspace |
| standalone/client.tsx | React root for the independent application |
| standalone/worker.ts | HTTP routing, security headers, authentication and state API |
| standalone/auth.ts | D1 user login, session lookup, throttle, logout and expiry |
| standalone/storage.ts | Per-record storage and atomic versioned updates |
| standalone/build.mjs | Bundles UI inline and builds one self-contained Worker |
| standalone/base-schema.sql | Base 28-table design, including runtime users |
| standalone/schema.sql | Four live adapter tables |
| tests/engine.test.ts | Nine business-logic tests |
| tests/staff-auth.test.ts | Eight legacy/shared authentication and permission tests |
| tests/standalone.test.ts | Six independent auth, route and transaction tests |
| app/api, app/chatgpt-auth.ts, worker/index.ts | Original Sites/Vinext server and outer identity integration |
| scripts, vendor, components, hooks, examples | Retained starter/tooling/component source |
| package.json, pnpm-lock.yaml | Dependency declarations and exact resolved versions |

## API contract

| Method/path | Behaviour |
| --- | --- |
| GET / | Login/application HTML with per-response script nonce |
| GET /api/auth | Public session summary or null; no password hash/token in JSON |
| POST /api/auth | JSON action login, logout or heartbeat |
| GET /api/state | Authorized role-redacted state plus integer version |
| POST /api/state | JSON action, payload and expected version; runs server engine and atomic storage update |
| GET /api/backup | Owner-only business export in farmcare-records-v1 format |
| GET /favicon.ico | Empty 204 response |

Typical write body: `{"action":"sale","payload":{...},"version":7}`.
Write bodies must be JSON objects and at most 65,536 bytes. Cross-origin POST
requests are rejected when the Origin header differs from the request origin.
Sessions use the Secure/HttpOnly/SameSite=Strict __Host-farmcare-staff cookie.
Do not remove session checks to enable another deployment or mobile frontend.

Business actions: product, price, customer, supplier, purchase, sale, payment,
cheque, chequeStatus, cancel, return, supplierReturn, expense, adjust, writeoff,
shift and settings. Unknown actions are rejected. Cashier access is restricted
to sale, customer (credit limit up to 5,000) and customer payment. All successful
engine operations add an audit entry.

## Data layout actually used

The runtime uses users, farmcare_access_sessions, farmcare_login_throttle,
farmcare_revision and farmcare_records. The remaining base tables are NOT a
live normalized projection. Querying the base sales table will not produce
the live sales report for this release.

farmcare_records has a primary key (kind,id), position and JSON data. Kinds are:
products, customers, suppliers, sales, purchases, ledger, cheques, expenses,
sms, audit, shifts, returns, cash and settings. A product includes its batches;
a sale includes its line items. Settings is a single record with ID settings.
Money and quantities in these JSON objects use JavaScript numbers rounded to
two decimals by the engine. Integer-cents/milliunit columns in the reserved
typed tables do not describe this adapter's current JSON numeric encoding.

readState uses one D1 batch transaction to read revision and records consistently.
writeState computes changed records, increments revision only if the expected
version matches, and gates every insert/update/delete on that version and a
random operation key inside the same D1 batch transaction. A stale writer changes
neither records nor version. A database failure rolls back the entire batch.
The engine works on a structured clone, so rejected business operations do not
mutate the caller's stock in memory. This is version conflict protection, not
a general durable client-request idempotency protocol.

There is no pagination: all business records are currently loaded on each state
read/write. Individual JSON records over 1,500,000 encoded bytes are rejected
before storage. Large product-batch histories and an expanding shop history
need pagination, indexed reporting, archival strategy and measured Free-plan
CPU/query monitoring. No maximum sustained production throughput was verified.

## UI and data boundaries

The owner sees all records. Cashiers receive products without batch cost, their
own sales without cost/profit, customer information and customer ledger entries.
They do not receive supplier, cash, expenses, cheque or audit data. Restrictions
are independently enforced on writes. Monetary report correctness also depends
on correct operator entries and the known limitations in the operating guide.

Held bills and demo edits are memory-only. The demo does not populate D1.
Other tabs receive account-change notifications via BroadcastChannel. Epoch
guards prevent a late fetch for a previous account from repopulating the UI.
No service worker, offline sync queue, real bank integration, SMS sender,
background backup scheduler or restore endpoint is present.

## Verification evidence and limits

23 tests passed (9 engine, 8 shared/legacy auth, 6 standalone). TypeScript checks
and the standalone bundle build passed. After simplifying an equivalent crypto
helper expression that generated an editor warning, 14 authentication/standalone
tests passed again. Before deployment the entire editor source was copied back
and matched the built file exactly; Cloudflare reported no editor problems.
Deployment fa0a8c81 was observed Active/Latest and its login page rendered.
The owner later reported successful login and working functions. A complete
independent acceptance run on populated shop data, backup restoration and
physical hardware remains outstanding.
