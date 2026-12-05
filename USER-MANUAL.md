# FarmCare user manual

Farm Care Poultry Pharmacy • Release 2026-10-24-r1 • 24 October 2026

## 1. Getting started

Open https://farmcare-system.hello-farmcare.workers.dev/ in your browser on the
laptop or phone. Use a reliable internet connection. This release needs the
internet to log in and save live records; offline billing is not implemented.
Bookmark this address. A purchased domain is not required for this address.

Sign in using your own staff account. Himazs is the owner account and Mohammed
is the cashier account. Use the passwords supplied during your setup; passwords
are deliberately not printed in this guide. Username matching ignores case.
Five incorrect account passwords cause a 15-minute account lock. There is also
a 20-attempt limit per network IP over a 15-minute window. Stop retrying and
wait if the system reports a temporary lock.

Choose Logout before handing the shared laptop to another person. Switching
accounts locks other open FarmCare tabs. The screen also locks after 30 minutes
without activity, and a server session lasts at most 12 hours. Log in again
when prompted. Do not assume that closing a browser tab is the same as logout.

## 2. Who can do what

| Action | Owner | Cashier |
| --- | --- | --- |
| Create sales and view own sales | Yes | Yes |
| Add customers | Yes | Yes, credit limit up to LKR 5,000 |
| Receive customer loan payments | Yes | Yes |
| Apply sale discounts | Yes | No |
| Add products, stock and suppliers | Yes | No |
| Change prices and stock counts | Yes | No |
| Manage cheques, returns and cancellations | Yes | No |
| View cost, profit, supplier information and audit | Yes | No |
| Expenses, cash shifts, reports, settings and backups | Yes | No |

The cashier has Overview, New sale, Customers, Credit & payments and My sales.
These restrictions are enforced by the server, not only by hiding menu items.
The cashier cannot sell a product flagged for an owner price review when an
available batch cost exceeds its selling price.

## 3. First-day setup

1. Sign in as owner. Open Settings → Edit shop details. Enter the shop name,
   address, telephone and receipt footer. Save and check the result.
2. Open Suppliers → Add supplier. Enter the company, contact person, phone and
   credit terms in days. Credit terms do not create a complete invoice-ageing
   schedule in this release.
3. Open Inventory → Add product. Enter its name, unique code/barcode, category,
   brand if needed, unit, selling price, reorder level and cold-chain flag.
   Adding a product alone does not add stock.
4. Open Purchases → Receive stock (also available from Inventory). Select the
   supplier and product; enter invoice, batch, expiry, quantity, unit cost,
   amount paid and payment method. Save one product/batch per entry. For a
   multi-product supplier invoice, enter its lines carefully under the same
   invoice reference and keep the supplier's original document.
5. Open Customers → Add customer. Enter name, farm, optional mobile/address,
   credit limit and SMS preference. Mobile numbers, when entered, must use
   the local 07XXXXXXXX format and must not duplicate another customer.
6. Count the starting till cash. Open Expenses & cash → Open / close shift.
   Choose Open and enter the opening cash amount. Only one shift can be open.

Existing customer debts, supplier opening balances and historical sales do
not have a general import screen. Arrange a reviewed migration rather than
creating invented transactions. Choose and document an opening date.

## 4. Making a sale

1. Open New sale, or press F2. Search by product name or code. A keyboard-style
   barcode scanner can enter text into the focused search box; scanner/printer
   hardware has not been acceptance-tested.
2. Click products to add them to Current bill. Adjust quantities or remove an
   item. Check the product unit before using a decimal quantity.
3. Select a customer for credit, part-paid or cheque sales. Walk-in is suitable
   for fully paid sales. The displayed loan is the customer's current total.
4. The owner may enter a discount in LKR. Cashiers must leave it at zero.
5. Select the payment method and enter the amount received. Use full total
   fills in the exact bill total. Save bill once and wait for confirmation.
6. Review the receipt. Use Print / Save PDF if required. In the print dialog,
   choose a printer or Save as PDF. A physical receipt printer is not required
   to save the bill; receipt paper sizing still needs hardware testing.

| Payment method | Behaviour |
| --- | --- |
| Cash | Enter the actual amount applied to the bill; the received amount goes into the cash log |
| Card / Bank transfer | Records noncash payment; it does not charge a card or contact a bank |
| Credit | Records zero received and adds the full bill to the selected customer's debt |
| Part-payment | Records received cash and adds the remainder to customer debt |
| Cheque | Leaves the bill unpaid; register the cheque separately and settle only when cleared |

The received amount cannot exceed the bill total. This version does not have
a tendered-cash/change calculator: if a customer hands over more, give change
separately and enter only the amount applied to the bill. Example: bill LKR
1,250, cash handed over LKR 2,000 → return LKR 750 and record LKR 1,250 received.

For a LKR 2,000 part-payment bill with LKR 500 received, select the customer,
choose Part-payment and enter 500. The cash log increases by 500 and the loan
increases by 1,500. The total debt must remain within the customer's credit limit.
Part-payment is treated as cash; mixed cash/card splitting is not implemented.

Stock is allocated from the earliest-expiring eligible batches first (FEFO).
Expired stock and insufficient unexpired stock are blocked. Batch cost is
calculated by the server; typing a different client-side cost cannot override it.
Selling prices and discounts are not a dedicated tax/VAT calculation system.

## 5. Held bills, connection failures and conflicts

Hold bill for this session temporarily stores the cart in the current tab.
Resume it from Held bills. It does not reserve stock and does not save a sale.
Held bills are cleared on logout/account change and are not a durable backup.

If saving fails, do not repeatedly click Save. Check your connection, refresh
the records and inspect recent sales/My sales to see whether the bill already
exists before entering it again. A lost network response can leave you unsure
whether a save completed. Compare bill number, time, customer and amount.

If another session changed the data, the server rejects the stale save. Refresh,
review the latest state and retry the intended operation once. The application
does not automatically retry a sale. Internet failure is not an offline mode.

Explore demo is a separate, temporary sample workspace for the owner. Its banner
says Demo workspace and changes stay in that tab. Exit demo returns to cloud
records. Demo data must not be mistaken for saved business records.

## 6. Inventory, batches and prices

Inventory shows selling price, remaining stock and reorder alerts. The Batch &
expiry register shows each batch, expiry, remaining quantity and owner-visible
unit cost. Expired stock is blocked from sale. The overview also flags batches
already expired or expiring within 90 days.

Use Receive stock for a new delivery. Always verify the batch, expiry and cost
against the supplier's document. Check for an entry already made before posting
again: duplicate supplier invoices/stock receipts are not comprehensively blocked
by this adapter. An incorrect receipt does not have a general purchase-edit
workflow; review corrections with the owner/developer rather than deleting SQL.

Use Update price for future sales. It does not rewrite the prices already stored
on previous bills. Use Stock count only after physically counting a batch. Select
the correct product and that product's batch, enter the final counted quantity
(not the adjustment difference) and give a reason. The action is audited.
The cold-chain flag is a label, not refrigerator-temperature monitoring.

## 7. Customer loans and supplier payments

Customers displays each credit limit and total outstanding loan. Credit &
payments shows the account ledger. Positive amounts increase the amount owed;
negative amounts settle or reduce it. Cashiers see customer accounts only.

To receive a payment, choose Record payment → customer → correct customer →
amount → Cash, Bank transfer or Card. The amount must be positive and no greater
than the current debt. Cash payments increase the cash log. Selecting Card or
Bank transfer only records a payment already handled outside the application.

For supplier payments, the owner chooses supplier and the correct supplier in
Record payment. Cash reduces the cash log; noncash methods do not. Use the cheque
register for cheques. Purchases → Paid shows the amount paid at stock receipt;
later supplier repayments are ledger entries and are not fully allocated back
to individual invoice balances. Use the account ledger for the current payable.

Full FIFO invoice allocation, due-date ageing and customer/supplier statement
workflows are not implemented. Returns reduce current account debt, not a
complete invoice allocation schedule. Keep supporting payment references.

Record bad debt is owner-only. Choose the customer, amount within the loan,
and a reason. It reduces the loan and records a noncash bad-debt expense.

## 8. Cheques

The owner opens Cheques → Register cheque. Choose Received for a customer's
cheque or Issued for a supplier cheque, then the matching party, cheque number,
bank, amount and cheque date. Verify the correct party: the form lists both
customers and suppliers but the server checks the direction's account type.

| Current status | Allowed next status |
| --- | --- |
| Pending | Deposited or Cancelled |
| Deposited | Cleared, Returned or Cancelled |
| Cleared | Returned |
| Returned / Cancelled | No further transition |

Cleared settles the account once, subject to the outstanding balance. Returning
a previously cleared cheque restores the debt. Repeating a transition is
rejected. Statuses are entered manually; there is no bank connection. Even an
issued cheque follows the release's Deposited step before Cleared.

## 9. Sales returns and refunds

Only the owner can process returns. Open Returns → Sales return. Select the
original bill and an item belonging to that same bill. Enter a quantity within
the remaining sold quantity, stock condition, refund method and reason.

Resellable returns put stock back into its original batch. An expired batch
cannot be returned as resellable; damaged returns do not put sellable stock back.
The return value is prorated for the original bill discount. Customer debt is
reduced first; any remainder becomes a refund amount. A Cash refund reduces
the cash log immediately. Bank transfer records the chosen method but does not
send money. Complete the real transfer separately.

The Refund due column displays the recorded refund amount even where Cash was
chosen. It is not a reliable unpaid-refund status tracker. Do not pay it again
without checking the return's payment method and the cash log/supporting record.
There is no later-refund-settlement workflow for a pending refund in this release.

## 10. Supplier returns and bill cancellation

For damaged/expired stock returned to a supplier, open Returns → Return to
supplier. Select the original purchase, quantity within available stock and a
reason. It reduces that purchase's batch stock and the supplier's current
payable first. Any remainder is recorded as money due back to the shop; actual
receipt and refund tracking need a separate reviewed record.

To cancel an incorrect sale, the owner opens Reports and chooses Cancel on a
completed bill, then gives a reason. A cancelled bill is retained for history;
stock and the bill's customer credit/cash effects are reversed. Cancellation is
blocked where the bill has a return, or where a credited customer has relevant
later settlements. Review a return/refund instead in those cases. Cancellation
does not initiate any real-world bank/card refund.

## 11. Expenses and daily cash

Open Expenses & cash → Record expense. Choose category, description and amount.
Ordinary expenses in this release are cash expenses and reduce the cash log.
Do not enter a noncash bank expense through this screen expecting it to leave
cash unchanged. Bad-debt writeoffs are the separately handled noncash case.

Open a cash shift with counted opening money. At closing, choose Open / close
shift → Close and enter physically counted closing cash. The system calculates
expected cash from the opening amount plus logged cash movements since opening,
and shows counted minus expected as the difference. Card and bank-transfer
payments do not add to expected till cash. Cash supplier payments, cash stock
payments, expenses and cash refunds reduce it. Review differences against receipts
and the real till. Close the existing shift before opening another.

## 12. Reports and receipts

Reports has a month selector, Export sales CSV, Print / PDF and bill-level
Receipt/Cancel actions. Monthly net sales subtract recorded sales returns;
gross profit uses batch costs and discounts, and net profit also subtracts
recorded expenses. These are management figures based on entered records, not
a complete statutory accounting or audited financial-reporting package.

The sales CSV contains bill, date, status, customer, total, paid and gross profit.
It can include cancelled bills: check the status column before adding totals.
Receipt reprints show the bill's saved information; they do not create another
sale. A receipt's Credit at sale is the balance created by that bill, not the
customer's current account balance after later repayments.

## 13. SMS, activity and settings

SMS & activity displays message drafts and the audit trail. **No live SMS is
sent in this release.** A customer's SMS checkbox allows drafting messages;
it does not connect a provider or guarantee delivery. A gateway account,
approved sender details, secret configuration and delivery/retry implementation
are still required. Do not tell a customer that a queued draft was delivered.

The owner can review the most recent 100 audit events in the UI. Older records
can remain in storage/backups. Shop details in Settings affect receipt branding.
The uploaded chicken logo is not applied yet; FC is the current placeholder.
There is no general self-service staff/password management screen.

## 14. Backup routine

At the end of each day, sign in as owner → Settings → Download backup. Save the
JSON file with its date in a private folder and keep a separate copy away from
the shop laptop. Check that the file opens as JSON and contains the expected
date and records. A sales CSV alone is not a full business backup.

The owner-only /api/backup endpoint is another export format. Neither business
export contains staff password hashes or login sessions. There is no tested
one-click restore/import screen. Keep the original backup unchanged and involve
a developer to validate and rehearse recovery in a separate database. Do not
paste JSON into the SQL console. This source-code ZIP is not a backup of your
current stock, sales or customer balances.

## 15. Daily checklist

| Start of day | End of day |
| --- | --- |
| Confirm internet and correct account | Check recent sales and returns |
| Confirm live workspace, not demo | Compare loan payments with receipts |
| Count cash and open shift | Count cash and close shift |
| Review low stock and expiry alerts | Review cash difference and expenses |
| Check prices before billing | Download full backup and log out |

Before using this as the only shop record, complete a controlled acceptance
test of all payment methods, stock deductions, returns, cheques, role restrictions,
backup files and failure recovery. Keep separate records during the pilot.

## 16. Troubleshooting

| Message or symptom | What to do |
| --- | --- |
| Incorrect username/password | Check username and keyboard; avoid repeated retries |
| Too many attempts | Wait 15 minutes before another attempt |
| Session expired/account changed | Log in again; check whether another tab changed the account |
| Insufficient unexpired stock | Check the correct product, unit and batches; expired stock cannot be sold |
| Customer credit limit exceeded | Receive payment or ask the owner to review the account; do not bypass the limit |
| Owner permission required | Log out and let the owner use their own account |
| Owner price review | Owner checks selling price against available batch costs |
| Another session changed your data | Refresh, check whether the intended transaction exists, then retry carefully |
| Invalid cheque transition | Follow the permitted status order; do not repeat clearing |
| FarmCare temporarily unavailable | Check internet and Cloudflare/database status; avoid inventing replacement entries |
| SQL console syntax error | SQL belongs in the database console; JavaScript belongs in the Worker editor |

## 17. Still to complete

Live SMS delivery/retries, offline billing, automatic backups, tested restoration,
Excel import, complete invoice ageing/FIFO allocations, opening-balance migration,
staff-management UI, original logo integration and physical printer acceptance
are pending. See Docs/KNOWN-LIMITATIONS.md before planning a full launch.
