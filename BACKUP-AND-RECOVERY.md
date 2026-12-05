# Backup and recovery

## This ZIP versus business backups

This ZIP contains application code, database structure and documentation. It
does not contain current products, stock, sales, loans, suppliers or cash records.
Keep it together with dated business backups, but do not confuse the two.

## Current business export options

1. Owner → Settings → Download backup produces JSON with format farmcare-v1,
   created timestamp and state. This export comes from the owner's loaded UI
   state; refresh records before exporting for an up-to-date snapshot.
2. Owner-authenticated GET /api/backup produces format farmcare-records-v1,
   exportedAt, version and state from a consistent database read.
3. Reports → Export sales CSV is a report, not a full business backup.

Business JSON exports do not include authentication tables, password hashes,
session cookies or Cloudflare account credentials. Neither option automatically
creates a tested disaster-recovery image of the complete D1 database.

## Daily procedure

Refresh as owner, download a backup, confirm the date/record counts, and retain
the original file. Keep dated copies in a private location and a second copy
separate from the shop laptop. Protect customer phone, debt and financial data.
Do not upload real backups to public source repositories or demo environments.
Choose and document retention and access rules for your shop.

## Recovery boundaries

There is no one-click restore button, restore endpoint or verified automatic
recovery script in this release. Do not paste a business JSON file into the SQL
console. Do not run sample data or empty-state initialization over real records.
Cloudflare's account backup/recovery facilities, where available under your plan,
are separate from these application exports; inspect their current controls
and available restore points before relying on them.

A developer-led recovery should first preserve the current database, identify
the export format, validate every entity/reference, map the state into a separate
test database's farmcare_records, set a coherent revision, create staff credentials
separately, and compare totals/stock/loans against the original export. Rehearse
logins and transactions in that isolated environment before deciding on a live
cutover. This is a recovery outline, not a claim of an implemented restore tool.

For a code update, record the old Worker deployment and schema version, take a
business backup, and isolate verification from live data. Rolling back the code
does not undo business writes made after deployment. Never assume code and data
rollback are interchangeable.
