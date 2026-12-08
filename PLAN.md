# Plan: Personal / Business / Both + encrypted backup

Scope: individuals and small-to-medium businesses (one owner, a handful of
products or services, monthly figures). No payroll, tax filing, invoicing or
multi-user accounts.

## Modes
`AppMode { personal, business, both }` on the store (default `personal`, so
existing users see no change).
- personal: today's app.
- business: home shows business totals; personal folders hidden, not deleted.
- both: `BothView { separate, merged }`.
  - separate: personal and business totals side by side, never added together.
  - merged: business profit × `ownerPayShare` (0–100%, default 0) is added to
    personal income as "Pay from business". Nothing else crosses over.

## Business data (`BusinessData`, in `business.dart`)
- `name`
- `revenue: List<BizLine>`: money in (sales, services, other), each with an
  amount and a `BillingCycle` (same cycles as personal bills).
- `costs: List<BizLine>`: money out, each with `kind` fixed | variable.
- `products: List<Product>`: name + `priceHistory: List<PricePoint(date,
  price)>`, kept sorted by date; current price = latest point.
- `counts: List<MonthCount(month "YYYY-MM", customers, commissions,
  commissionTotal)>`: one entry per month.

### Calculations (pure functions on BusinessData, all per month)
- `monthlyRevenue`, `monthlyCosts`, `fixedCosts`, `variableCosts`
- `profit = revenue - costs`; `margin% = profit / revenue` (0 if no revenue)
- `revenuePerCustomer` (latest month with customers > 0)
- `breakEvenCustomers = ceil(fixedCosts / (revenuePerCustomer -
  variableCostPerCustomer))`; null when it can't be reached
- `avgCommission = commissionTotal / commissions`
- `priceChangePercent(product)`: first → latest price
- `ownerPay = max(profit, 0) × ownerPayShare`

## Demo data
`ExpenseStore.demo()` loads a sample personal + business set into memory, or
saves to its own key `expense_tracker_demo_v1`, never `expense_tracker_v1`.
Leaving demo reloads the real data untouched. Export is disabled in demo.

## Save format and migration
- Saved JSON gets `schema` (int). No field = schema 1 (≤ 1.4.1).
- Schema 2 adds `mode`, `bothView`, `ownerPayShare`, `business`.
- `migrate(Map json) -> Map` runs steps 1→2→… on a copy; it never edits the
  input. Unknown future schema = refuse to load, keep the data, show a
  message ("update the app").
- Before saving a migrated blob, the original string is copied to
  `expense_tracker_v1_backup_s<old schema>`. If migration throws, the old
  blob stays and the app starts with defaults in memory only (no save).

## Export / import (`backup.dart`)
Plain backup (inside the encryption):
`{format:"expencyview-backup", schema, appVersion, exportedAt, data:{...}}`.

Encrypted file (`.expencyview`, JSON text):
`{format:"expencyview-encrypted", v:1, kdf:"PBKDF2-HMAC-SHA256",
iterations, salt, iv, data}` (base64; `data` = AES-256-GCM ciphertext + tag).
- Key: PBKDF2-SHA256, 16-byte random salt, 600,000 iterations (OWASP).
- 12-byte random IV per export. Passphrase ≥ 8 chars, never stored.
- UI warns: a lost passphrase cannot be recovered.

Import order (nothing is overwritten until every step passes):
1. Parse the outer JSON and check format / version.
2. Derive the key and decrypt. A GCM tag failure means a wrong passphrase or
   a changed file.
3. Parse the inner backup, check the format, migrate it to the current
   schema, and load it into a scratch store.
4. Show a summary (folders, items, business y/n) and ask to replace.
5. Back up the current blob to `expense_tracker_v1_before_import`, then
   apply.

## Views (later UI work)
- Settings → "How you use ExpencyView": Personal / Business / Both.
- Business home: Revenue, Costs, Profit and margin cards, a break-even line,
  a price-history sparkline per product, and a month counts table.
- Wide screen: the business card goes in the left panel in Both mode.

## Handoff
Built (100 tests pass, analyze clean, wasm build OK):
- Data layer, migration, encrypted backup (see above).
- All UI text in `strings.dart`; `strings_en.txt` / `strings_en_new.txt`
  are the English lists sent for translation. Spanish goes in
  `strings_es.dart` as `'key': 'texto'`.
- Welcome: language dropdown (US/MX flags), Personal / Business / Both
  cards (each starts its setup), "Try a demo".
- Business dashboard: profit/loss by week/month/quarter/year, margin,
  cost-to-revenue, money in/out editors, customers & commissions, break-even,
  what-if estimator, prices with change % and a price what-if.
- Compare tab (Business mode) / Compare button (Both mode).
- Demo: memory-only store, permanent header + exit, 5 animated pointers.
- Share button (app bar + Settings), Ko-fi link (hidden until `kofiUrl` is
  set), review prompt after the 3rd visit (never again once answered).
- Wide screen: "At a glance" shows personal, business or both by mode;
  business-only right panel lists costs.
Spanish fully translated (strings_es.dart). Left: set `kofiUrl`; Material's own built-in
labels (e.g. "Back" tooltips) stay English until flutter_localizations is
added; timing 600k PBKDF2 on a real phone.
