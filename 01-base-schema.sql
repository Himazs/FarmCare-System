-- FarmCare standalone Cloudflare D1 schema, version 1.
-- Money is integer LKR cents. Quantities use 1/1000 of the product unit.
-- No user credentials, customer information, demo data or opening balances.
PRAGMA foreign_keys = ON;
CREATE TABLE IF NOT EXISTS schema_migrations (
  version INTEGER PRIMARY KEY, applied_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY, username TEXT NOT NULL COLLATE NOCASE UNIQUE,
  role TEXT NOT NULL CHECK(role IN ('owner','cashier')),
  password_hash TEXT NOT NULL, password_salt TEXT NOT NULL,
  password_iterations INTEGER NOT NULL CHECK(password_iterations >= 100000),
  active INTEGER NOT NULL DEFAULT 1 CHECK(active IN (0,1)),
  failed_attempts INTEGER NOT NULL DEFAULT 0 CHECK(failed_attempts >= 0),
  locked_until INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS sessions (
  token_hash TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES users(id),
  created_at INTEGER NOT NULL, last_seen INTEGER NOT NULL, expires_at INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS sessions_user ON sessions(user_id);
CREATE INDEX IF NOT EXISTS sessions_expiry ON sessions(expires_at);
CREATE TABLE IF NOT EXISTS settings (
  key TEXT PRIMARY KEY, value_json TEXT NOT NULL CHECK(json_valid(value_json)),
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS customers (
  id TEXT PRIMARY KEY, name TEXT NOT NULL CHECK(length(trim(name)) > 0),
  farm_name TEXT NOT NULL DEFAULT '', mobile TEXT,
  address TEXT NOT NULL DEFAULT '', farm_type TEXT NOT NULL DEFAULT 'other',
  credit_limit_cents INTEGER NOT NULL DEFAULT 500000 CHECK(credit_limit_cents >= 0),
  sms_enabled INTEGER NOT NULL DEFAULT 1 CHECK(sms_enabled IN (0,1)),
  notes TEXT NOT NULL DEFAULT '', created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE UNIQUE INDEX IF NOT EXISTS customers_mobile ON customers(mobile) WHERE mobile IS NOT NULL AND mobile <> '';
CREATE INDEX IF NOT EXISTS customers_name ON customers(name);
CREATE TABLE IF NOT EXISTS suppliers (
  id TEXT PRIMARY KEY, name TEXT NOT NULL CHECK(length(trim(name)) > 0),
  contact_name TEXT NOT NULL DEFAULT '', phone TEXT NOT NULL DEFAULT '',
  address TEXT NOT NULL DEFAULT '', bank_details TEXT NOT NULL DEFAULT '',
  credit_days INTEGER NOT NULL DEFAULT 30 CHECK(credit_days >= 0),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS products (
  id TEXT PRIMARY KEY, code TEXT NOT NULL COLLATE NOCASE UNIQUE,
  name TEXT NOT NULL CHECK(length(trim(name)) > 0),
  category TEXT NOT NULL, brand TEXT NOT NULL DEFAULT '', unit TEXT NOT NULL,
  pack_size TEXT NOT NULL DEFAULT '', selling_price_cents INTEGER NOT NULL CHECK(selling_price_cents >= 0),
  reorder_qty_milli INTEGER NOT NULL DEFAULT 0 CHECK(reorder_qty_milli >= 0),
  cold_chain INTEGER NOT NULL DEFAULT 0 CHECK(cold_chain IN (0,1)),
  loose_units INTEGER NOT NULL DEFAULT 0 CHECK(loose_units IN (0,1)),
  active INTEGER NOT NULL DEFAULT 1 CHECK(active IN (0,1)),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS products_name ON products(name);
CREATE TABLE IF NOT EXISTS purchases (
  id TEXT PRIMARY KEY, supplier_id TEXT NOT NULL REFERENCES suppliers(id),
  invoice_no TEXT NOT NULL, invoice_date TEXT NOT NULL, due_date TEXT,
  total_cents INTEGER NOT NULL CHECK(total_cents >= 0),
  paid_cents INTEGER NOT NULL DEFAULT 0 CHECK(paid_cents >= 0 AND paid_cents <= total_cents),
  status TEXT NOT NULL DEFAULT 'posted' CHECK(status IN ('posted','cancelled')),
  created_by TEXT NOT NULL REFERENCES users(id),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(supplier_id,invoice_no)
);
CREATE INDEX IF NOT EXISTS purchases_supplier_date ON purchases(supplier_id,invoice_date);
CREATE TABLE IF NOT EXISTS stock_batches (
  id TEXT PRIMARY KEY, product_id TEXT NOT NULL REFERENCES products(id),
  purchase_id TEXT REFERENCES purchases(id), batch_no TEXT NOT NULL,
  manufactured_on TEXT, expires_on TEXT NOT NULL,
  unit_cost_cents INTEGER NOT NULL CHECK(unit_cost_cents >= 0),
  received_qty_milli INTEGER NOT NULL CHECK(received_qty_milli > 0),
  remaining_qty_milli INTEGER NOT NULL CHECK(remaining_qty_milli >= 0),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS batches_fefo ON stock_batches(product_id,expires_on,id) WHERE remaining_qty_milli > 0;
CREATE INDEX IF NOT EXISTS batches_expiry ON stock_batches(expires_on) WHERE remaining_qty_milli > 0;
CREATE TABLE IF NOT EXISTS purchase_items (
  id TEXT PRIMARY KEY, purchase_id TEXT NOT NULL REFERENCES purchases(id),
  batch_id TEXT NOT NULL REFERENCES stock_batches(id), product_id TEXT NOT NULL REFERENCES products(id),
  qty_milli INTEGER NOT NULL CHECK(qty_milli > 0), free_qty_milli INTEGER NOT NULL DEFAULT 0 CHECK(free_qty_milli >= 0),
  unit_cost_cents INTEGER NOT NULL CHECK(unit_cost_cents >= 0),
  discount_cents INTEGER NOT NULL DEFAULT 0 CHECK(discount_cents >= 0),
  line_total_cents INTEGER NOT NULL CHECK(line_total_cents >= 0)
);
CREATE INDEX IF NOT EXISTS purchase_items_purchase ON purchase_items(purchase_id);
CREATE TABLE IF NOT EXISTS sales (
  id TEXT PRIMARY KEY, bill_no TEXT NOT NULL UNIQUE,
  customer_id TEXT REFERENCES customers(id), cashier_id TEXT NOT NULL REFERENCES users(id),
  business_date TEXT NOT NULL, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  subtotal_cents INTEGER NOT NULL CHECK(subtotal_cents >= 0),
  discount_cents INTEGER NOT NULL DEFAULT 0 CHECK(discount_cents >= 0 AND discount_cents <= subtotal_cents),
  total_cents INTEGER NOT NULL CHECK(total_cents = subtotal_cents - discount_cents),
  cost_cents INTEGER NOT NULL CHECK(cost_cents >= 0),
  paid_cents INTEGER NOT NULL DEFAULT 0 CHECK(paid_cents >= 0 AND paid_cents <= total_cents),
  credit_cents INTEGER NOT NULL CHECK(credit_cents = total_cents - paid_cents),
  payment_method TEXT NOT NULL CHECK(payment_method IN ('cash','card','transfer','credit','part_payment','cheque')),
  due_date TEXT, status TEXT NOT NULL DEFAULT 'posted' CHECK(status IN ('posted','cancelled')),
  cancellation_reason TEXT, cancelled_at TEXT, cancelled_by TEXT REFERENCES users(id),
  request_key TEXT NOT NULL UNIQUE,
  CHECK(credit_cents = 0 OR customer_id IS NOT NULL)
);
CREATE INDEX IF NOT EXISTS sales_date ON sales(business_date,created_at);
CREATE INDEX IF NOT EXISTS sales_cashier_date ON sales(cashier_id,business_date);
CREATE INDEX IF NOT EXISTS sales_customer_date ON sales(customer_id,business_date);
CREATE TABLE IF NOT EXISTS sale_items (
  id TEXT PRIMARY KEY, sale_id TEXT NOT NULL REFERENCES sales(id),
  product_id TEXT NOT NULL REFERENCES products(id), batch_id TEXT NOT NULL REFERENCES stock_batches(id),
  qty_milli INTEGER NOT NULL CHECK(qty_milli > 0),
  returned_qty_milli INTEGER NOT NULL DEFAULT 0 CHECK(returned_qty_milli >= 0 AND returned_qty_milli <= qty_milli),
  unit_price_cents INTEGER NOT NULL CHECK(unit_price_cents >= 0),
  unit_cost_cents INTEGER NOT NULL CHECK(unit_cost_cents >= 0),
  discount_cents INTEGER NOT NULL DEFAULT 0 CHECK(discount_cents >= 0),
  line_total_cents INTEGER NOT NULL CHECK(line_total_cents >= 0)
);
CREATE INDEX IF NOT EXISTS sale_items_sale ON sale_items(sale_id);
CREATE INDEX IF NOT EXISTS sale_items_product ON sale_items(product_id);
CREATE TABLE IF NOT EXISTS customer_ledger (
  id TEXT PRIMARY KEY, customer_id TEXT NOT NULL REFERENCES customers(id),
  kind TEXT NOT NULL CHECK(kind IN ('opening','sale','payment','return','cheque_settlement','cheque_bounce','writeoff','cancellation')),
  amount_cents INTEGER NOT NULL, reference TEXT NOT NULL,
  request_key TEXT NOT NULL UNIQUE, created_by TEXT NOT NULL REFERENCES users(id),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS customer_ledger_account ON customer_ledger(customer_id,created_at,id);
CREATE TABLE IF NOT EXISTS supplier_ledger (
  id TEXT PRIMARY KEY, supplier_id TEXT NOT NULL REFERENCES suppliers(id),
  kind TEXT NOT NULL CHECK(kind IN ('opening','purchase','payment','return','cheque_settlement','cheque_bounce','cancellation')),
  amount_cents INTEGER NOT NULL, reference TEXT NOT NULL,
  request_key TEXT NOT NULL UNIQUE, created_by TEXT NOT NULL REFERENCES users(id),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS supplier_ledger_account ON supplier_ledger(supplier_id,created_at,id);
CREATE TABLE IF NOT EXISTS payments (
  id TEXT PRIMARY KEY, customer_id TEXT REFERENCES customers(id), supplier_id TEXT REFERENCES suppliers(id),
  method TEXT NOT NULL CHECK(method IN ('cash','card','transfer','cheque')),
  amount_cents INTEGER NOT NULL CHECK(amount_cents > 0), reference TEXT NOT NULL DEFAULT '',
  created_by TEXT NOT NULL REFERENCES users(id), created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  request_key TEXT NOT NULL UNIQUE,
  CHECK((customer_id IS NOT NULL) <> (supplier_id IS NOT NULL))
);
CREATE TABLE IF NOT EXISTS payment_allocations (
  id TEXT PRIMARY KEY, payment_id TEXT NOT NULL REFERENCES payments(id),
  sale_id TEXT REFERENCES sales(id), purchase_id TEXT REFERENCES purchases(id),
  amount_cents INTEGER NOT NULL CHECK(amount_cents > 0),
  CHECK((sale_id IS NOT NULL) <> (purchase_id IS NOT NULL))
);
CREATE INDEX IF NOT EXISTS allocations_payment ON payment_allocations(payment_id);
CREATE INDEX IF NOT EXISTS allocations_sale ON payment_allocations(sale_id);
CREATE TABLE IF NOT EXISTS cheques (
  id TEXT PRIMARY KEY, direction TEXT NOT NULL CHECK(direction IN ('received','issued')),
  cheque_no TEXT NOT NULL, bank TEXT NOT NULL, branch TEXT NOT NULL DEFAULT '',
  customer_id TEXT REFERENCES customers(id), supplier_id TEXT REFERENCES suppliers(id),
  amount_cents INTEGER NOT NULL CHECK(amount_cents > 0), cheque_date TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','deposited','cleared','returned','cancelled')),
  reference TEXT NOT NULL DEFAULT '', created_by TEXT NOT NULL REFERENCES users(id),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(bank,cheque_no,direction),
  CHECK((direction='received' AND customer_id IS NOT NULL AND supplier_id IS NULL) OR (direction='issued' AND supplier_id IS NOT NULL AND customer_id IS NULL))
);
CREATE INDEX IF NOT EXISTS cheques_due ON cheques(status,cheque_date);
CREATE TABLE IF NOT EXISTS returns (
  id TEXT PRIMARY KEY, sale_id TEXT REFERENCES sales(id), purchase_id TEXT REFERENCES purchases(id),
  reason TEXT NOT NULL CHECK(length(trim(reason)) > 0),
  value_cents INTEGER NOT NULL CHECK(value_cents >= 0),
  cost_reversed_cents INTEGER NOT NULL CHECK(cost_reversed_cents >= 0),
  credit_reduction_cents INTEGER NOT NULL DEFAULT 0 CHECK(credit_reduction_cents >= 0),
  refund_due_cents INTEGER NOT NULL CHECK(refund_due_cents >= 0),
  refund_paid_cents INTEGER NOT NULL DEFAULT 0 CHECK(refund_paid_cents >= 0 AND refund_paid_cents <= refund_due_cents),
  created_by TEXT NOT NULL REFERENCES users(id), created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  request_key TEXT NOT NULL UNIQUE,
  CHECK(value_cents=credit_reduction_cents+refund_due_cents),
  CHECK((sale_id IS NOT NULL) <> (purchase_id IS NOT NULL))
);
CREATE TABLE IF NOT EXISTS return_items (
  id TEXT PRIMARY KEY, return_id TEXT NOT NULL REFERENCES returns(id),
  sale_item_id TEXT REFERENCES sale_items(id), purchase_item_id TEXT REFERENCES purchase_items(id),
  batch_id TEXT NOT NULL REFERENCES stock_batches(id), qty_milli INTEGER NOT NULL CHECK(qty_milli > 0),
  disposition TEXT NOT NULL CHECK(disposition IN ('resellable','damaged','expired','supplier')),
  value_cents INTEGER NOT NULL CHECK(value_cents >= 0),
  CHECK((sale_item_id IS NOT NULL) <> (purchase_item_id IS NOT NULL))
);
CREATE INDEX IF NOT EXISTS return_items_return ON return_items(return_id);
CREATE TABLE IF NOT EXISTS expenses (
  id TEXT PRIMARY KEY, business_date TEXT NOT NULL, category TEXT NOT NULL,
  amount_cents INTEGER NOT NULL CHECK(amount_cents > 0), note TEXT NOT NULL,
  noncash INTEGER NOT NULL DEFAULT 0 CHECK(noncash IN (0,1)),
  created_by TEXT NOT NULL REFERENCES users(id), created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS expenses_date ON expenses(business_date);
CREATE TABLE IF NOT EXISTS cash_shifts (
  id TEXT PRIMARY KEY, opened_by TEXT NOT NULL REFERENCES users(id),
  opened_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  opening_cents INTEGER NOT NULL CHECK(opening_cents >= 0),
  closed_by TEXT REFERENCES users(id), closed_at TEXT,
  counted_cents INTEGER CHECK(counted_cents >= 0), expected_cents INTEGER, difference_cents INTEGER
);
CREATE UNIQUE INDEX IF NOT EXISTS cash_one_open_shift ON cash_shifts((1)) WHERE closed_at IS NULL;
CREATE TABLE IF NOT EXISTS cash_movements (
  id TEXT PRIMARY KEY, shift_id TEXT REFERENCES cash_shifts(id),
  amount_cents INTEGER NOT NULL CHECK(amount_cents <> 0),
  kind TEXT NOT NULL, reference TEXT NOT NULL,
  created_by TEXT NOT NULL REFERENCES users(id), created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  request_key TEXT NOT NULL UNIQUE
);
CREATE INDEX IF NOT EXISTS cash_movements_shift ON cash_movements(shift_id,created_at);
CREATE TABLE IF NOT EXISTS stock_movements (
  id TEXT PRIMARY KEY, batch_id TEXT NOT NULL REFERENCES stock_batches(id),
  qty_milli INTEGER NOT NULL CHECK(qty_milli <> 0),
  kind TEXT NOT NULL CHECK(kind IN ('opening','purchase','sale','return','supplier_return','adjustment','cancellation')),
  reference TEXT NOT NULL, reason TEXT NOT NULL DEFAULT '',
  created_by TEXT NOT NULL REFERENCES users(id), created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  request_key TEXT NOT NULL UNIQUE
);
CREATE INDEX IF NOT EXISTS stock_movements_batch ON stock_movements(batch_id,created_at);
CREATE TABLE IF NOT EXISTS price_history (
  id TEXT PRIMARY KEY, product_id TEXT NOT NULL REFERENCES products(id),
  old_price_cents INTEGER NOT NULL, new_price_cents INTEGER NOT NULL CHECK(new_price_cents >= 0),
  changed_by TEXT NOT NULL REFERENCES users(id), changed_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS sms_outbox (
  id TEXT PRIMARY KEY, customer_id TEXT NOT NULL REFERENCES customers(id),
  destination TEXT NOT NULL, message TEXT NOT NULL, event_key TEXT NOT NULL UNIQUE,
  status TEXT NOT NULL DEFAULT 'queued' CHECK(status IN ('queued','sending','sent','failed','unknown','disabled')),
  attempts INTEGER NOT NULL DEFAULT 0 CHECK(attempts >= 0), next_attempt_at INTEGER,
  provider_reference TEXT, last_error TEXT, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, sent_at TEXT
);
CREATE INDEX IF NOT EXISTS sms_pending ON sms_outbox(status,next_attempt_at);
CREATE TABLE IF NOT EXISTS audit_log (
  id TEXT PRIMARY KEY, actor_id TEXT NOT NULL REFERENCES users(id), action TEXT NOT NULL,
  entity_type TEXT NOT NULL, entity_id TEXT NOT NULL,
  detail_json TEXT NOT NULL DEFAULT '{}' CHECK(json_valid(detail_json)),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS audit_date ON audit_log(created_at);
CREATE TABLE IF NOT EXISTS operation_keys (
  request_key TEXT PRIMARY KEY, actor_id TEXT NOT NULL REFERENCES users(id),
  action TEXT NOT NULL, result_reference TEXT NOT NULL, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS document_sequences (
  name TEXT NOT NULL, year INTEGER NOT NULL, next_value INTEGER NOT NULL CHECK(next_value > 0),
  PRIMARY KEY(name,year)
);
INSERT OR IGNORE INTO schema_migrations(version) VALUES(1);
