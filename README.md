# FarmCare Poultry Pharmacy — Owner pilot

A private owner workspace using Vinext / React on Cloudflare Workers and D1. This is a working pilot, not the completed SRS rollout.

## Implemented
- Product catalogue, prices, categories, units, cold-chain marker, batch stock receipts, expiry blocking and first-expiry-first-out billing.
- Customer registration, credit limits, cash/card/transfer/part-payment/credit sales, ledger collections.
- Suppliers, purchase entries, payables, payments, supplier returns.
- Cheque register with controlled transitions; clearing settles debt and bouncing a cleared cheque restores it.
- Sales returns, discount-adjusted profit reversal, damaged/resellable handling; cancellation with settlement safeguards.
- Expenses, bad debts, cash opening/closing reconciliation, monthly net sales and gross/net profit.
- Printable receipts and reports, CSV sales export, JSON backup download, read-only audit history in the UI.
- Held bills in the current signed-in session; they are cleared on logout. Demo mode is memory-only and does not touch live records.
- Authenticated owner records with server-side validation, compare-and-swap writes and conflict detection. Server prices and batch costs are authoritative.

## Setup
The existing Site identity is in `.openai/hosting.json`. Do not create a second Site for this checkout. Sites handles hosted authentication, D1 binding and migrations. Dependencies use the supplied project package manager.

Run tests: `node --experimental-strip-types --test tests/engine.test.ts tests/staff-auth.test.ts`.
Run type checks: `node node_modules/typescript/bin/tsc --noEmit`.
Build through the Sites skill's `scripts/build-site.mjs` helper. Apply `drizzle/*.sql` in order for local D1. Local and hosted data are separate.

## Not yet implemented / acceptance limits
SMS provider delivery and retries; offline billing synchronization; scheduled backups and restore; Excel opening-data import; FIFO allocation and full invoice ageing; customer statements; SMS templates; barcode labels; Unicode-specific printing and actual printer setup. SMS entries are message drafts and have not been sent. Browser print supports saving PDF; CSV opens in Excel but is not XLSX. Product search matches code or name; barcode scanner hardware has not been tested.

Cash expenses are assumed paid in cash. A sales-return cash refund affects the drawer only when Cash is selected; pending refunds remain payable and require manual follow-up. Supplier-return refunds are recorded as due back and not treated as collected cash. Payment collections reduce account balances; individual invoice allocation is not tracked yet.

The pilot stores each owner's aggregate state in a single versioned D1 row. This provides atomic multi-record calculations for a small pilot. It must be normalized into transactional ledger tables before the SRS's full multi-year volumes and cashier concurrency. The UI shows the latest 100 audit entries; earlier entries remain in backups. Daily or monthly reports recalculate from current bill status; backdated cancellation periods need accounting review.

Private Site access remains owner-only at the ChatGPT layer. On the shared shop laptop, FarmCare then requires a staff login: owner or cashier. This app login does not grant anyone new access to the private Site. Complete acceptance testing with the shop owner before entering operational pharmacy records. No sample medicines, stock or customer balances are preloaded into live storage. Demo records are explicitly labelled and isolated.

## Start using the pilot
1. Open the private URL while signed in with the owning ChatGPT account.
2. Explore demo for a safe walkthrough; leave demo to use cloud records.
3. Add shop details, products, suppliers and customers.
4. Receive stock with the true batch cost and expiry date.
5. Open a shift, make a test bill, inspect its receipt and the stock/credit ledger.
6. Download a JSON backup after testing. Save your real opening data for after acceptance.

SMS credentials must be configured as runtime secrets in a later integration. Do not put passwords, API keys or gateway tokens in source or backups.


## Staff logins
The two staff accounts are configured in the `FARMCARE_ACCOUNTS` runtime secret. Source code contains no shop passwords or their hashes. This secret contains usernames, roles, random salts, PBKDF2-SHA256 hashes and iteration counts. Password verification uses 100,000 iterations, compatible with Workers Web Crypto. To change an account, configure a fresh salted hash through Sites environment secrets and deploy; existing sessions whose stored account hash no longer matches are rejected.

The private ChatGPT sign-in remains the outer access gate. Staff then enter FarmCare usernames and passwords. Session tokens are random 256-bit values, stored only as SHA256 digests in D1, and returned in Secure, HttpOnly, SameSite=Strict cookies. Sessions expire after 30 minutes without activity or 12 hours absolute. Five failed attempts lock that username for 15 minutes. Login attempts and sessions are scoped to the shop's platform identity. Logout deletes the session and wipes the client state, cart, receipt and held bills; same-browser tabs are notified to lock. Request epochs discard late responses after logout.

Cashiers can register customers with a maximum initial credit limit of LKR 5,000, create undiscounted sales at server-authoritative prices, receive customer loan payments, view customer balances and reprint their own sales. Costs, profit, suppliers, expenses, audits, SMS records and owner sales are removed from cashier API responses. Supplier actions, product/price/stock updates, discounts, cancellations, returns, cheques, write-offs and settings require the owner. An owner must log in to approve these actions; there is no cashier bypass.

The app runs under HTTPS when hosted. Local HTTP previews do not accept the production Secure staff cookie; login/session behavior is additionally tested using an in-memory SQLite D1 adapter. Do not remove cookie security for previews.
