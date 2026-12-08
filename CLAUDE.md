# ExpencyView

Free, private expense tracker. Flutter **web only**, hosted on GitHub Pages
(https://kerziahharris.github.io/expencyview/). No backend, no accounts.

## Stack
- Flutter 3.50 (`~/Documents/flutter/bin/flutter`), Dart 3. UI imports
  `package:material_ui` (not `flutter/material.dart`); `cupertino_ui` for the
  swipe-back page transition.
- Packages: shared_preferences, url_launcher, web, cryptography.
- Built with `--wasm` in CI (`.github/workflows/deploy-web.yml`): tests run,
  then build and deploy on every push to `main`.

## File map (lib/)
- `main.dart` app shell: theme, UiScale (90% zoom), PageView tabs, footer
  (only Home/Personal, Business, Calculator) + top-right tab menu for the
  rest (Budget, Chart, Compare, Learn), wide-screen 3-column layout, Learn
  tour. Off-screen tabs don't rebuild on data changes (`_Frozen`). Tests
  open tabs with `test/tabs.dart` (`openTab`, `hasTab`).
- `store.dart` ExpenseStore (ChangeNotifier): all state, totals, persistence.
- `models.dart` Folder / EntryFile / enums. `budget.dart` Estimated Budget.
- `business.dart` business data + calculations. `migration.dart` save-format
  versions. `backup.dart` encrypted export/import. `backup_page.dart` its UI.
- Pages: `home_page`, `chart_page`, `budget_page`, `learn_page`,
  `calculator_page`, `settings_page`, `accessibility`, `feedback_page`.
- `tour.dart` guided budget tour plus the shared `_TourFrame` / card widgets;
  its `part` files `tour_business.dart` (business setup tour: name/type,
  how you get paid (BizStyle), what you sell, money out in themed steps
  like the budget tour (space, supplies, running, fees & marketing),
  customers for sell-products only) and `tour_business_items.dart`
  (suggested cost lines per step / BizType). Tours return
  `tourChangeChoice` when "Back to the 3 choices" is tapped (welcome only).
  `welcome.dart` welcome (language, mode choice, demo link) / update pop-up
  (offers "Add a business" to personal users).
- Business has two styles (`BizStyle`, chosen in the tour): **jobs**
  (per-job work: calendar of jobs picked from Products; finished months
  pop up once per run to be logged as money in, see Past revenue) and
  **products** (each product has price, unit cost, sold per month; money
  in / product costs come from those; customers + what-if).
  `business_page.dart` dashboard in the personal home's style (reuses
  `IncomeStrip`, `SummaryCard`, `HomeSection`, `EmptyHint` from home_page)
  + editors. `business_calendar.dart` jobs calendar (week / month / year),
  day sheet, month-log pop-up, Past revenue card. `compare_page.dart`
  options grouped into one container per topic ("Flour", "Ink"), in
  supplies/marketing: replaces Estimated Budget in Business mode, its own
  tab in Both mode.
  `business_tour.dart` only re-exports the business tour.
- `wide_layout.dart` side panels; each can be minimized (ids saved in
  `ev_collapsed_panels`).
- `demo.dart` demo intro, "Demo Mode" header, animated pointers.
  `app_controls.dart` (InheritedWidget: enter/exit demo, language).
- `strings.dart` ALL UI text (`L.someKey`, `L.fn(value)`); `strings_es.dart`
  Mexican Spanish by the same keys (missing = English). Add new text to
  strings.dart only, never inline. `language_picker.dart` flags dropdown +
  "translations may be wrong" note. Learn/glossary/finance stay English
  (Learn is hidden in Spanish).
  Translations: `python3 tool/i18n_import_es.py . <file.txt>` merges a
  translated `key = text` file into strings_es.dart (checks keys and
  {placeholders}); `python3 tool/i18n_export_new.py .` writes
  strings_en_new.txt with English keys that have no Spanish yet.
- `device_prefs.dart` language, visit count, review prompt (own keys, never
  in backups). `share.dart` share sheet / copy link, `kofiUrl`.
- `finance.dart` dated benchmark rates + loan/growth math. `glossary.dart`.
- `theme.dart` palettes (standard + high contrast), `money()` formatting.
- `*_web.dart` / `*_stub.dart` pairs: conditional imports for browser-only code.
- `web/index.html` safe-area host, zoom lock, edge-swipe guard, GoatCounter.

## Storage
- One JSON blob in shared_preferences (browser localStorage) under
  `expense_tracker_v1` (localStorage key `flutter.expense_tracker_v1`).
- Has a `schema` number; `migration.dart` upgrades old saves and keeps a copy
  of the pre-migration blob under `expense_tracker_v1_backup_s<N>`.
- Demo data is in memory only (`ExpenseStore.demo()` has no storage), so it
  can't be saved over real data; ExpenseApp swaps stores and rebuilds.
- Device keys: `ev_language`, `ev_visits`, `ev_review_done`,
  `ev_collapsed_panels`.
- Saves are debounced 400 ms; look settings save immediately; `saveNow()` on
  app hide.
- Only network calls: GoatCounter "new-user"/"returning-user" count, the
  embedded Google feedback form, and links the user taps.

## Commands (run in this folder)
```
~/Documents/flutter/bin/flutter analyze
~/Documents/flutter/bin/flutter test
~/Documents/flutter/bin/flutter run -d web-server --web-port 8080 --web-hostname 127.0.0.1
~/Documents/flutter/bin/flutter build web --release --wasm
```

## Rules
- The user commits and pushes; don't unless asked.
- Learn/Calculator: estimates only, never name real banks or give advice.
- Text contrast ≥ 4.5:1; check 320pt-wide phones at 200% text.
- Never send user-entered data anywhere.
