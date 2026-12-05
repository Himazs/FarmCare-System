# Current limitations and remaining work

This documents the delivered release, not a list of features already completed.

## Not implemented or not complete

- Live SMS delivery, provider integration, approved sender configuration, delivery
  receipts, retry policy and duplicate-send protection. Current messages are drafts.
- Offline billing, durable held bills, offline authentication and safe resync.
- Automatic backups, tested restore, retention and disaster-recovery rehearsal.
- Excel imports, general opening-balance migration and complete invoice statements.
- Invoice-level FIFO repayment allocation and full receivable/payable ageing.
- A general self-service staff/password management interface.
- Original uploaded logo integration; the actual image is not in this ZIP.
- Receipt printer/scanner hardware acceptance and paper-size tuning.
- A production load/CPU benchmark, pagination and large-history reporting.

## Important existing behaviour

- Live business entities are in farmcare_records JSON, not in the reserved typed
  sales/purchases/customer tables. The users table is an exception and is live.
- Purchases are entered one product/batch at a time. Duplicate receipt/invoice
  detection and safe purchase corrections need further work.
- Later supplier payments update the account ledger, not the initial Paid column
  on each purchase. Full invoice allocation is not implemented.
- Account returns reduce current account debt before recording a refund amount.
  A pending refund cannot be fully settled/marked paid through a later workflow.
  The Refund due column is not a reliable remaining-unpaid balance after Cash
  was chosen; verify the payment method and cash record before paying again.
- Bank/Card selections record payments already handled externally. No funds move.
  Part-payment is treated as cash. Ordinary expense entries reduce cash.
- Cash received cannot exceed bill total; there is no tendered/change calculator.
- Current credit and financial figures are management records, not a complete
  tax, statutory accounting or audited reporting system.
- There is no durable client-request key for a retry after a lost response.
  Version checks protect stale writes; operators must inspect records before
  recreating a transaction whose outcome is uncertain.
- UI audit shows the latest 100 events. All state reads load current history.
  Large per-record product histories can eventually reach the record-size guard.
- Settings backup and /api/backup use different export envelopes. Restore code
  must recognize both explicitly rather than blindly importing JSON into SQL.

Keep a separate record during the pilot and complete acceptance/recovery work
before treating FarmCare as the sole authoritative shop record. New functionality
must be tested against isolated data before changing the live Worker/database.
