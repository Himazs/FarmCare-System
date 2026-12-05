# Database dictionary

Generated from the exact SQL files in this package. The database has 32 authored tables.

The standalone runtime uses **users** plus the four **farmcare_*** adapter tables. Other base tables are reserved designs, not the live financial store. Live entity records are JSON in farmcare_records. Do not query reserved sales/purchases tables expecting the current UI history.

## audit_log

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| actor_id | TEXT | NOT NULL | — | users.id |
| action | TEXT | NOT NULL | — | — |
| entity_type | TEXT | NOT NULL | — | — |
| entity_id | TEXT | NOT NULL | — | — |
| detail_json | TEXT | NOT NULL | '{}' | — |
| created_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |

Indexes: audit_date, sqlite_autoindex_audit_log_1 (unique).

## cash_movements

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| shift_id | TEXT | Nullable | — | cash_shifts.id |
| amount_cents | INTEGER | NOT NULL | — | — |
| kind | TEXT | NOT NULL | — | — |
| reference | TEXT | NOT NULL | — | — |
| created_by | TEXT | NOT NULL | — | users.id |
| created_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |
| request_key | TEXT | NOT NULL | — | — |

Indexes: cash_movements_shift, sqlite_autoindex_cash_movements_2 (unique), sqlite_autoindex_cash_movements_1 (unique).

## cash_shifts

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| opened_by | TEXT | NOT NULL | — | users.id |
| opened_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |
| opening_cents | INTEGER | NOT NULL | — | — |
| closed_by | TEXT | Nullable | — | users.id |
| closed_at | TEXT | Nullable | — | — |
| counted_cents | INTEGER | Nullable | — | — |
| expected_cents | INTEGER | Nullable | — | — |
| difference_cents | INTEGER | Nullable | — | — |

Indexes: cash_one_open_shift (unique), sqlite_autoindex_cash_shifts_1 (unique).

## cheques

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| direction | TEXT | NOT NULL | — | — |
| cheque_no | TEXT | NOT NULL | — | — |
| bank | TEXT | NOT NULL | — | — |
| branch | TEXT | NOT NULL | '' | — |
| customer_id | TEXT | Nullable | — | customers.id |
| supplier_id | TEXT | Nullable | — | suppliers.id |
| amount_cents | INTEGER | NOT NULL | — | — |
| cheque_date | TEXT | NOT NULL | — | — |
| status | TEXT | NOT NULL | 'pending' | — |
| reference | TEXT | NOT NULL | '' | — |
| created_by | TEXT | NOT NULL | — | users.id |
| created_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |
| updated_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |

Indexes: cheques_due, sqlite_autoindex_cheques_2 (unique), sqlite_autoindex_cheques_1 (unique).

## customer_ledger

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| customer_id | TEXT | NOT NULL | — | customers.id |
| kind | TEXT | NOT NULL | — | — |
| amount_cents | INTEGER | NOT NULL | — | — |
| reference | TEXT | NOT NULL | — | — |
| request_key | TEXT | NOT NULL | — | — |
| created_by | TEXT | NOT NULL | — | users.id |
| created_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |

Indexes: customer_ledger_account, sqlite_autoindex_customer_ledger_2 (unique), sqlite_autoindex_customer_ledger_1 (unique).

## customers

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| name | TEXT | NOT NULL | — | — |
| farm_name | TEXT | NOT NULL | '' | — |
| mobile | TEXT | Nullable | — | — |
| address | TEXT | NOT NULL | '' | — |
| farm_type | TEXT | NOT NULL | 'other' | — |
| credit_limit_cents | INTEGER | NOT NULL | 500000 | — |
| sms_enabled | INTEGER | NOT NULL | 1 | — |
| notes | TEXT | NOT NULL | '' | — |
| created_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |

Indexes: customers_name, customers_mobile (unique), sqlite_autoindex_customers_1 (unique).

## document_sequences

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| name | TEXT | Primary key; NOT NULL | — | — |
| year | INTEGER | Primary key; NOT NULL | — | — |
| next_value | INTEGER | NOT NULL | — | — |

Indexes: sqlite_autoindex_document_sequences_1 (unique).

## expenses

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| business_date | TEXT | NOT NULL | — | — |
| category | TEXT | NOT NULL | — | — |
| amount_cents | INTEGER | NOT NULL | — | — |
| note | TEXT | NOT NULL | — | — |
| noncash | INTEGER | NOT NULL | 0 | — |
| created_by | TEXT | NOT NULL | — | users.id |
| created_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |

Indexes: expenses_date, sqlite_autoindex_expenses_1 (unique).

## farmcare_access_sessions

**Runtime:** Used by the standalone adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| token_hash | TEXT | Primary key | — | — |
| user_id | TEXT | NOT NULL | — | users.id |
| account_hash | TEXT | NOT NULL | — | — |
| created_at | INTEGER | NOT NULL | — | — |
| last_seen | INTEGER | NOT NULL | — | — |
| expires_at | INTEGER | NOT NULL | — | — |

Indexes: farmcare_access_expiry, sqlite_autoindex_farmcare_access_sessions_1 (unique).

## farmcare_login_throttle

**Runtime:** Used by the standalone adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| key | TEXT | Primary key | — | — |
| attempts | INTEGER | NOT NULL | — | — |
| started_at | INTEGER | NOT NULL | — | — |

Indexes: sqlite_autoindex_farmcare_login_throttle_1 (unique).

## farmcare_records

**Runtime:** Used by the standalone adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| kind | TEXT | Primary key; NOT NULL | — | — |
| id | TEXT | Primary key; NOT NULL | — | — |
| position | INTEGER | NOT NULL | — | — |
| data | TEXT | NOT NULL | — | — |

Indexes: sqlite_autoindex_farmcare_records_1 (unique).

## farmcare_revision

**Runtime:** Used by the standalone adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | INTEGER | Primary key | — | — |
| version | INTEGER | NOT NULL | 0 | — |
| operation_key | TEXT | NOT NULL | '' | — |

Indexes: none beyond the declared keys.

## operation_keys

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| request_key | TEXT | Primary key | — | — |
| actor_id | TEXT | NOT NULL | — | users.id |
| action | TEXT | NOT NULL | — | — |
| result_reference | TEXT | NOT NULL | — | — |
| created_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |

Indexes: sqlite_autoindex_operation_keys_1 (unique).

## payment_allocations

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| payment_id | TEXT | NOT NULL | — | payments.id |
| sale_id | TEXT | Nullable | — | sales.id |
| purchase_id | TEXT | Nullable | — | purchases.id |
| amount_cents | INTEGER | NOT NULL | — | — |

Indexes: allocations_sale, allocations_payment, sqlite_autoindex_payment_allocations_1 (unique).

## payments

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| customer_id | TEXT | Nullable | — | customers.id |
| supplier_id | TEXT | Nullable | — | suppliers.id |
| method | TEXT | NOT NULL | — | — |
| amount_cents | INTEGER | NOT NULL | — | — |
| reference | TEXT | NOT NULL | '' | — |
| created_by | TEXT | NOT NULL | — | users.id |
| created_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |
| request_key | TEXT | NOT NULL | — | — |

Indexes: sqlite_autoindex_payments_2 (unique), sqlite_autoindex_payments_1 (unique).

## price_history

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| product_id | TEXT | NOT NULL | — | products.id |
| old_price_cents | INTEGER | NOT NULL | — | — |
| new_price_cents | INTEGER | NOT NULL | — | — |
| changed_by | TEXT | NOT NULL | — | users.id |
| changed_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |

Indexes: sqlite_autoindex_price_history_1 (unique).

## products

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| code | TEXT | NOT NULL | — | — |
| name | TEXT | NOT NULL | — | — |
| category | TEXT | NOT NULL | — | — |
| brand | TEXT | NOT NULL | '' | — |
| unit | TEXT | NOT NULL | — | — |
| pack_size | TEXT | NOT NULL | '' | — |
| selling_price_cents | INTEGER | NOT NULL | — | — |
| reorder_qty_milli | INTEGER | NOT NULL | 0 | — |
| cold_chain | INTEGER | NOT NULL | 0 | — |
| loose_units | INTEGER | NOT NULL | 0 | — |
| active | INTEGER | NOT NULL | 1 | — |
| created_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |

Indexes: products_name, sqlite_autoindex_products_2 (unique), sqlite_autoindex_products_1 (unique).

## purchase_items

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| purchase_id | TEXT | NOT NULL | — | purchases.id |
| batch_id | TEXT | NOT NULL | — | stock_batches.id |
| product_id | TEXT | NOT NULL | — | products.id |
| qty_milli | INTEGER | NOT NULL | — | — |
| free_qty_milli | INTEGER | NOT NULL | 0 | — |
| unit_cost_cents | INTEGER | NOT NULL | — | — |
| discount_cents | INTEGER | NOT NULL | 0 | — |
| line_total_cents | INTEGER | NOT NULL | — | — |

Indexes: purchase_items_purchase, sqlite_autoindex_purchase_items_1 (unique).

## purchases

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| supplier_id | TEXT | NOT NULL | — | suppliers.id |
| invoice_no | TEXT | NOT NULL | — | — |
| invoice_date | TEXT | NOT NULL | — | — |
| due_date | TEXT | Nullable | — | — |
| total_cents | INTEGER | NOT NULL | — | — |
| paid_cents | INTEGER | NOT NULL | 0 | — |
| status | TEXT | NOT NULL | 'posted' | — |
| created_by | TEXT | NOT NULL | — | users.id |
| created_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |

Indexes: purchases_supplier_date, sqlite_autoindex_purchases_2 (unique), sqlite_autoindex_purchases_1 (unique).

## return_items

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| return_id | TEXT | NOT NULL | — | returns.id |
| sale_item_id | TEXT | Nullable | — | sale_items.id |
| purchase_item_id | TEXT | Nullable | — | purchase_items.id |
| batch_id | TEXT | NOT NULL | — | stock_batches.id |
| qty_milli | INTEGER | NOT NULL | — | — |
| disposition | TEXT | NOT NULL | — | — |
| value_cents | INTEGER | NOT NULL | — | — |

Indexes: return_items_return, sqlite_autoindex_return_items_1 (unique).

## returns

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| sale_id | TEXT | Nullable | — | sales.id |
| purchase_id | TEXT | Nullable | — | purchases.id |
| reason | TEXT | NOT NULL | — | — |
| value_cents | INTEGER | NOT NULL | — | — |
| cost_reversed_cents | INTEGER | NOT NULL | — | — |
| credit_reduction_cents | INTEGER | NOT NULL | 0 | — |
| refund_due_cents | INTEGER | NOT NULL | — | — |
| refund_paid_cents | INTEGER | NOT NULL | 0 | — |
| created_by | TEXT | NOT NULL | — | users.id |
| created_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |
| request_key | TEXT | NOT NULL | — | — |

Indexes: sqlite_autoindex_returns_2 (unique), sqlite_autoindex_returns_1 (unique).

## sale_items

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| sale_id | TEXT | NOT NULL | — | sales.id |
| product_id | TEXT | NOT NULL | — | products.id |
| batch_id | TEXT | NOT NULL | — | stock_batches.id |
| qty_milli | INTEGER | NOT NULL | — | — |
| returned_qty_milli | INTEGER | NOT NULL | 0 | — |
| unit_price_cents | INTEGER | NOT NULL | — | — |
| unit_cost_cents | INTEGER | NOT NULL | — | — |
| discount_cents | INTEGER | NOT NULL | 0 | — |
| line_total_cents | INTEGER | NOT NULL | — | — |

Indexes: sale_items_product, sale_items_sale, sqlite_autoindex_sale_items_1 (unique).

## sales

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| bill_no | TEXT | NOT NULL | — | — |
| customer_id | TEXT | Nullable | — | customers.id |
| cashier_id | TEXT | NOT NULL | — | users.id |
| business_date | TEXT | NOT NULL | — | — |
| created_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |
| subtotal_cents | INTEGER | NOT NULL | — | — |
| discount_cents | INTEGER | NOT NULL | 0 | — |
| total_cents | INTEGER | NOT NULL | — | — |
| cost_cents | INTEGER | NOT NULL | — | — |
| paid_cents | INTEGER | NOT NULL | 0 | — |
| credit_cents | INTEGER | NOT NULL | — | — |
| payment_method | TEXT | NOT NULL | — | — |
| due_date | TEXT | Nullable | — | — |
| status | TEXT | NOT NULL | 'posted' | — |
| cancellation_reason | TEXT | Nullable | — | — |
| cancelled_at | TEXT | Nullable | — | — |
| cancelled_by | TEXT | Nullable | — | users.id |
| request_key | TEXT | NOT NULL | — | — |

Indexes: sales_customer_date, sales_cashier_date, sales_date, sqlite_autoindex_sales_3 (unique), sqlite_autoindex_sales_2 (unique), sqlite_autoindex_sales_1 (unique).

## schema_migrations

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| version | INTEGER | Primary key | — | — |
| applied_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |

Indexes: none beyond the declared keys.

## sessions

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| token_hash | TEXT | Primary key | — | — |
| user_id | TEXT | NOT NULL | — | users.id |
| created_at | INTEGER | NOT NULL | — | — |
| last_seen | INTEGER | NOT NULL | — | — |
| expires_at | INTEGER | NOT NULL | — | — |

Indexes: sessions_expiry, sessions_user, sqlite_autoindex_sessions_1 (unique).

## settings

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| key | TEXT | Primary key | — | — |
| value_json | TEXT | NOT NULL | — | — |
| updated_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |

Indexes: sqlite_autoindex_settings_1 (unique).

## sms_outbox

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| customer_id | TEXT | NOT NULL | — | customers.id |
| destination | TEXT | NOT NULL | — | — |
| message | TEXT | NOT NULL | — | — |
| event_key | TEXT | NOT NULL | — | — |
| status | TEXT | NOT NULL | 'queued' | — |
| attempts | INTEGER | NOT NULL | 0 | — |
| next_attempt_at | INTEGER | Nullable | — | — |
| provider_reference | TEXT | Nullable | — | — |
| last_error | TEXT | Nullable | — | — |
| created_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |
| sent_at | TEXT | Nullable | — | — |

Indexes: sms_pending, sqlite_autoindex_sms_outbox_2 (unique), sqlite_autoindex_sms_outbox_1 (unique).

## stock_batches

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| product_id | TEXT | NOT NULL | — | products.id |
| purchase_id | TEXT | Nullable | — | purchases.id |
| batch_no | TEXT | NOT NULL | — | — |
| manufactured_on | TEXT | Nullable | — | — |
| expires_on | TEXT | NOT NULL | — | — |
| unit_cost_cents | INTEGER | NOT NULL | — | — |
| received_qty_milli | INTEGER | NOT NULL | — | — |
| remaining_qty_milli | INTEGER | NOT NULL | — | — |
| created_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |

Indexes: batches_expiry, batches_fefo, sqlite_autoindex_stock_batches_1 (unique).

## stock_movements

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| batch_id | TEXT | NOT NULL | — | stock_batches.id |
| qty_milli | INTEGER | NOT NULL | — | — |
| kind | TEXT | NOT NULL | — | — |
| reference | TEXT | NOT NULL | — | — |
| reason | TEXT | NOT NULL | '' | — |
| created_by | TEXT | NOT NULL | — | users.id |
| created_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |
| request_key | TEXT | NOT NULL | — | — |

Indexes: stock_movements_batch, sqlite_autoindex_stock_movements_2 (unique), sqlite_autoindex_stock_movements_1 (unique).

## supplier_ledger

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| supplier_id | TEXT | NOT NULL | — | suppliers.id |
| kind | TEXT | NOT NULL | — | — |
| amount_cents | INTEGER | NOT NULL | — | — |
| reference | TEXT | NOT NULL | — | — |
| request_key | TEXT | NOT NULL | — | — |
| created_by | TEXT | NOT NULL | — | users.id |
| created_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |

Indexes: supplier_ledger_account, sqlite_autoindex_supplier_ledger_2 (unique), sqlite_autoindex_supplier_ledger_1 (unique).

## suppliers

**Runtime:** Reserved base schema; not used by the standalone business adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| name | TEXT | NOT NULL | — | — |
| contact_name | TEXT | NOT NULL | '' | — |
| phone | TEXT | NOT NULL | '' | — |
| address | TEXT | NOT NULL | '' | — |
| bank_details | TEXT | NOT NULL | '' | — |
| credit_days | INTEGER | NOT NULL | 30 | — |
| created_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |

Indexes: sqlite_autoindex_suppliers_1 (unique).

## users

**Runtime:** Used by the standalone adapter.

| Column | Type | Required / key | Default | Reference |
| --- | --- | --- | --- | --- |
| id | TEXT | Primary key | — | — |
| username | TEXT | NOT NULL | — | — |
| role | TEXT | NOT NULL | — | — |
| password_hash | TEXT | NOT NULL | — | — |
| password_salt | TEXT | NOT NULL | — | — |
| password_iterations | INTEGER | NOT NULL | — | — |
| active | INTEGER | NOT NULL | 1 | — |
| failed_attempts | INTEGER | NOT NULL | 0 | — |
| locked_until | INTEGER | NOT NULL | 0 | — |
| created_at | TEXT | NOT NULL | CURRENT_TIMESTAMP | — |

Indexes: sqlite_autoindex_users_2 (unique), sqlite_autoindex_users_1 (unique).

## JSON record kinds

products, customers, suppliers, sales, purchases, ledger, cheques, expenses, sms, audit, shifts, returns, cash and settings. Product batches and sale items are nested within their parent JSON entity. The engine source is the authoritative field/operation definition.

The full SQL includes CHECK constraints and conditional indexes. Consult the SQL files for these exact expressions; column lists alone do not encode all invariants.
