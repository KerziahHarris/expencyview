/// Per-job businesses: the jobs calendar (week / month / year), the sheet
/// for one day's jobs, the month-end "log it" pop-up and past revenue.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'business.dart';
import 'business_page.dart' show BizCard, BizPill, parseAmount;
import 'editors.dart' show SheetFrame;
import 'home_page.dart' show EmptyHint;
import 'models.dart';
import 'store.dart';
import 'strings.dart';
import 'theme.dart';

final _moneyInput = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];

String _plain(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

int _jobCount(Iterable<Job> list) => list.fold(0, (s, j) => s + j.qty);

/// The calendar container. [day] is the day the view is centred on;
/// [period] picks the week list, month grid or year of months.
class JobsCalendarCard extends StatelessWidget {
  const JobsCalendarCard({
    super.key,
    required this.store,
    required this.period,
    required this.day,
    required this.onDay,
    required this.onPeriod,
  });

  final ExpenseStore store;
  final Period period;
  final DateTime day;
  final ValueChanged<DateTime> onDay;
  final ValueChanged<Period> onPeriod;

  String get _title => switch (period) {
    Period.week => () {
      final (a, b) = periodRange(Period.week, day);
      return '${shortDate(a)} – ${shortDate(b)}';
    }(),
    Period.year => '${day.year}',
    _ => monthYear(day),
  };

  void _move(int dir) => onDay(switch (period) {
    Period.week => day.add(Duration(days: 7 * dir)),
    Period.year => DateTime(day.year + dir, day.month, 1),
    _ => DateTime(day.year, day.month + dir, 1),
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final b = store.business;
    final (from, to) = periodRange(
      period == Period.quarter ? Period.month : period,
      day,
    );
    final today = dateOnly(DateTime.now());
    final inRange = b.jobsBetween(from, to);
    final earned = BusinessData.sumJobs(inRange.where((j) => !j.date.isAfter(today)));
    final planned = BusinessData.sumJobs(inRange.where((j) => j.date.isAfter(today)));
    return BizCard(
      key: const Key('biz-calendar'),
      title: L.calendarTitle,
      accent: c.savingsGreen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                key: const Key('cal-prev'),
                tooltip: L.previous,
                onPressed: () => _move(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              // Tap the title to jump to any month and year.
              Expanded(
                child: Center(
                  child: TextButton(
                    key: const Key('cal-title'),
                    onPressed: () async {
                      final picked = await showDialog<DateTime>(
                        context: context,
                        builder: (_) => _MonthPicker(initial: day),
                      );
                      if (picked != null) onDay(picked);
                    },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            _title,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: c.text,
                            ),
                          ),
                        ),
                        Icon(Icons.arrow_drop_down, color: c.text),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                key: const Key('cal-next'),
                tooltip: L.next,
                onPressed: () => _move(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 6),
          switch (period) {
            Period.week => _WeekList(store: store, from: from),
            Period.year => _YearGrid(
              store: store,
              year: day.year,
              onMonth: (m) {
                onPeriod(Period.month);
                onDay(m);
              },
            ),
            _ => _MonthGrid(store: store, month: from),
          },
          const SizedBox(height: 10),
          BizPill(title: L.earned, detail: L.earnedNote, amount: money(earned)),
          BizPill(
            title: L.planned,
            detail: L.plannedNote,
            amount: money(planned),
          ),
          if (period == Period.month || period == Period.quarter)
            if (b.loggedFor(monthKey(from)) case final l?)
              BizPill(
                title: L.loggedBadge,
                amount: money(l.amount),
                detailColor: c.savingsGreen,
              ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              L.calendarHint,
              style: TextStyle(fontSize: 13, color: c.muted),
            ),
          ),
        ],
      ),
    );
  }
}

/// Year with arrows and a dropdown, then the 12 months to pick from.
class _MonthPicker extends StatefulWidget {
  const _MonthPicker({required this.initial});

  final DateTime initial;

  @override
  State<_MonthPicker> createState() => _MonthPickerState();
}

class _MonthPickerState extends State<_MonthPicker> {
  late int _year = widget.initial.year;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final now = DateTime.now().year;
    final years = [for (var y = now - 10; y <= now + 10; y++) y];
    if (!years.contains(_year)) years.add(_year);
    years.sort();
    return AlertDialog(
      title: Text(L.pickMonth),
      content: SizedBox(
        width: 320,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: L.previous,
                    onPressed: () => setState(() => _year--),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: DropdownButton<int>(
                      key: const Key('cal-year'),
                      isExpanded: true,
                      value: _year,
                      alignment: Alignment.center,
                      items: [
                        for (final y in years)
                          DropdownMenuItem(
                            value: y,
                            alignment: Alignment.center,
                            child: Text('$y'),
                          ),
                      ],
                      onChanged: (y) => setState(() => _year = y ?? _year),
                    ),
                  ),
                  IconButton(
                    tooltip: L.next,
                    onPressed: () => setState(() => _year++),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (var r = 0; r < 4; r++)
                Row(
                  children: [
                    for (var col = 1; col <= 3; col++)
                      () {
                        final m = DateTime(_year, r * 3 + col);
                        final selected = m.year == widget.initial.year &&
                            m.month == widget.initial.month;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: Material(
                              color: selected
                                  ? c.expenseBlue.withValues(alpha: 0.18)
                                  : c.row,
                              borderRadius: BorderRadius.circular(10),
                              child: InkWell(
                                key: Key('pick-month-${m.month}'),
                                borderRadius: BorderRadius.circular(10),
                                onTap: () => Navigator.pop(context, m),
                                child: SizedBox(
                                  height: 44,
                                  child: Center(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        monthShort(m),
                                        style: TextStyle(
                                          fontWeight: selected
                                              ? FontWeight.w800
                                              : FontWeight.w500,
                                          color: c.text,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }(),
                  ],
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(L.cancel),
        ),
      ],
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.store, required this.month});

  final ExpenseStore store;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final first = DateTime(month.year, month.month);
    final days = DateTime(month.year, month.month + 1, 0).day;
    // Group the month's jobs by day once, not once per day cell.
    final byDay = <int, List<Job>>{};
    for (final j in store.business.jobsBetween(
      first,
      DateTime(month.year, month.month, days),
    )) {
      byDay.putIfAbsent(j.date.day, () => []).add(j);
    }
    final lead = first.weekday - 1;
    final cells = <Widget>[
      for (final w in L.weekdayInitials)
        Center(
          child: ExcludeSemantics(
            child: Text(
              w,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: c.textSecondary,
              ),
            ),
          ),
        ),
      for (var i = 0; i < lead; i++) const SizedBox(),
      for (var d = 1; d <= days; d++)
        _DayCell(
          store: store,
          day: DateTime(month.year, month.month, d),
          jobs: byDay[d] ?? const [],
        ),
    ];
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += 7) {
      final row = cells.sublist(i, (i + 7).clamp(0, cells.length));
      while (row.length < 7) {
        row.add(const SizedBox());
      }
      rows.add(
        Row(
          children: [
            for (final cell in row)
              Expanded(
                child: Padding(padding: const EdgeInsets.all(2), child: cell),
              ),
          ],
        ),
      );
    }
    return Column(children: rows);
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.store,
    required this.day,
    required this.jobs,
  });

  final ExpenseStore store;
  final DateTime day;
  final List<Job> jobs;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final total = BusinessData.sumJobs(jobs);
    final today = dateOnly(DateTime.now());
    final isToday = day == today;
    final future = day.isAfter(today);
    final has = jobs.isNotEmpty;
    final fill = !has
        ? c.row
        : future
        ? c.expenseBlue.withValues(alpha: 0.18)
        : c.savingsGreen.withValues(alpha: 0.22);
    return Semantics(
      button: true,
      label: L.dayLabel(
        shortDate(day),
        L.jobsCount(_jobCount(jobs)),
        money(total),
      ),
      excludeSemantics: true,
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          key: Key('cal-day-${day.day}'),
          borderRadius: BorderRadius.circular(10),
          onTap: () => showDayJobs(context, store, day),
          child: Container(
            height: 52,
            padding: const EdgeInsets.all(3),
            decoration: isToday
                ? BoxDecoration(
                    border: Border.all(color: c.text, width: 2),
                    borderRadius: BorderRadius.circular(10),
                  )
                : null,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${day.day}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                      color: c.text,
                    ),
                  ),
                  if (has)
                    Text(
                      money(total.roundToDouble()),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WeekList extends StatelessWidget {
  const _WeekList({required this.store, required this.from});

  final ExpenseStore store;
  final DateTime from;

  @override
  Widget build(BuildContext context) {
    final names = L.weekdayInitials;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < 7; i++)
          () {
            final d = DateTime(from.year, from.month, from.day + i);
            final jobs = store.business.jobsOn(d);
            return BizPill(
              key: Key('week-day-$i'),
              title: '${names[i]} · ${shortDate(d)}',
              detail: jobs.isEmpty
                  ? null
                  : jobs.map((j) => '${j.qty} × ${j.label}').join(', '),
              amount: money(BusinessData.sumJobs(jobs)),
              onTap: () => showDayJobs(context, store, d),
            );
          }(),
      ],
    );
  }
}

class _YearGrid extends StatelessWidget {
  const _YearGrid({
    required this.store,
    required this.year,
    required this.onMonth,
  });

  final ExpenseStore store;
  final int year;
  final ValueChanged<DateTime> onMonth;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final b = store.business;
    Widget tile(int m) {
      final month = DateTime(year, m);
      final logged = b.loggedFor(monthKey(month)) != null;
      final total = b.jobMonthRevenue(month);
      return Padding(
        padding: const EdgeInsets.all(3),
        child: Material(
          color: logged ? c.savingsGreen.withValues(alpha: 0.22) : c.row,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            key: Key('cal-month-$m'),
            borderRadius: BorderRadius.circular(12),
            onTap: () => onMonth(month),
            child: SizedBox(
              height: 60,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            monthShort(month),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: c.text,
                            ),
                          ),
                          if (logged) ...[
                            const SizedBox(width: 2),
                            Icon(
                              Icons.check_circle,
                              size: 14,
                              color: c.text,
                              semanticLabel: L.loggedBadge,
                            ),
                          ],
                        ],
                      ),
                      Text(
                        money(total.roundToDouble()),
                        style: TextStyle(fontSize: 13, color: c.text),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (var r = 0; r < 4; r++)
          Row(
            children: [
              for (var col = 1; col <= 3; col++)
                Expanded(child: tile(r * 3 + col)),
            ],
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// One day's jobs
// ---------------------------------------------------------------------------

Future<void> showDayJobs(
  BuildContext context,
  ExpenseStore store,
  DateTime day,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: context.colors.pill,
  builder: (_) => _DaySheet(store: store, day: dateOnly(day)),
);

class _DaySheet extends StatefulWidget {
  const _DaySheet({required this.store, required this.day});

  final ExpenseStore store;
  final DateTime day;

  @override
  State<_DaySheet> createState() => _DaySheetState();
}

class _DaySheetState extends State<_DaySheet> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  String? _error;

  BusinessData get _b => widget.store.business;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  void _changed() {
    widget.store.updateBusiness();
    setState(() {});
  }

  void _addProduct(Product p) {
    final same = _b
        .jobsOn(widget.day)
        .where((j) => j.productId == p.id && j.price == (p.currentPrice ?? 0))
        .firstOrNull;
    if (same != null) {
      same.qty++;
    } else {
      _b.jobs.add(
        Job(
          date: widget.day,
          label: p.name,
          price: p.currentPrice ?? 0,
          productId: p.id,
        ),
      );
    }
    _changed();
  }

  void _addCustom() {
    final name = _name.text.trim();
    final price = parseAmount(_price.text);
    if (name.isEmpty || price == null || price < 0) {
      setState(() => _error = L.enterNameAmount);
      return;
    }
    _b.jobs.add(Job(date: widget.day, label: name, price: price));
    _name.clear();
    _price.clear();
    _error = null;
    _changed();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final jobs = _b.jobsOn(widget.day);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              shortDate(widget.day),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              '${L.jobsCount(_jobCount(jobs))} · ${money(BusinessData.sumJobs(jobs))}',
              style: TextStyle(color: c.textSecondary),
            ),
            const SizedBox(height: 12),
            if (jobs.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(L.noJobsDay, style: TextStyle(color: c.muted)),
              ),
            for (final j in jobs) _jobRow(j),
            const SizedBox(height: 12),
            Text(L.pickProduct, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            if (_b.products.isEmpty)
              Text(L.pickProductNone, style: TextStyle(color: c.muted))
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final p in _b.products)
                    ActionChip(
                      key: Key('pick-${p.name}'),
                      avatar: const Icon(Icons.add, size: 18),
                      label: Text('${p.name} · ${money(p.currentPrice ?? 0)}'),
                      onPressed: () => _addProduct(p),
                    ),
                ],
              ),
            const SizedBox(height: 16),
            Text(
              L.somethingElse,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('job-name'),
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: L.jobName),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('job-price'),
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: _moneyInput,
              decoration: InputDecoration(
                labelText: L.price,
                prefixText: '\$ ',
                errorText: _error,
              ),
              onSubmitted: (_) => _addCustom(),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('job-add'),
                onPressed: _addCustom,
                icon: const Icon(Icons.add),
                label: Text(L.add),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('day-done'),
              onPressed: () => Navigator.pop(context),
              child: Text(L.done),
            ),
          ],
        ),
      ),
    );
  }

  Widget _jobRow(Job j) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: c.row,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${j.qty} × ${j.label}',
                  style: TextStyle(fontSize: 16, color: c.text),
                ),
              ),
              Text(
                money(j.total),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: c.text,
                ),
              ),
              IconButton(
                tooltip: j.qty == 1 ? L.delete : L.fewer,
                onPressed: () {
                  if (j.qty > 1) {
                    j.qty--;
                  } else {
                    _b.jobs.remove(j);
                  }
                  _changed();
                },
                icon: Icon(
                  j.qty == 1 ? Icons.delete_outline : Icons.remove_circle_outline,
                ),
              ),
              IconButton(
                tooltip: L.more,
                onPressed: () {
                  j.qty++;
                  _changed();
                },
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Logging finished months
// ---------------------------------------------------------------------------

/// Asks, one month at a time, to log each finished month that has jobs.
/// Shown once per app run.
Future<void> promptMonthsToLog(BuildContext context, ExpenseStore store) async {
  for (final m in store.business.monthsToLog(DateTime.now())) {
    if (!context.mounted) return;
    final ok = await _logDialog(context, store, m);
    if (ok != true) return;
  }
}

bool monthPromptShown = false;

Future<bool?> _logDialog(
  BuildContext context,
  ExpenseStore store,
  DateTime month,
) => showDialog<bool>(
  context: context,
  builder: (_) => _LogDialog(store: store, month: month),
);

class _LogDialog extends StatefulWidget {
  const _LogDialog({required this.store, required this.month});

  final ExpenseStore store;
  final DateTime month;

  @override
  State<_LogDialog> createState() => _LogDialogState();
}

class _LogDialogState extends State<_LogDialog> {
  late final List<Job> _jobs = () {
    final (from, to) = periodRange(Period.month, widget.month);
    return widget.store.business.jobsBetween(from, to);
  }();
  late final double _total = BusinessData.sumJobs(_jobs);
  late final _ctrl = TextEditingController(text: _plain(_total));

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(L.monthOverTitle(monthYear(widget.month))),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(L.monthOverBody(L.jobsCount(_jobCount(_jobs)), money(_total))),
          const SizedBox(height: 12),
          TextField(
            key: const Key('log-amount'),
            controller: _ctrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: _moneyInput,
            decoration: InputDecoration(labelText: L.amount, prefixText: '\$ '),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: Text(L.later),
      ),
      FilledButton(
        key: const Key('log-it'),
        onPressed: () {
          widget.store.business.logMonth(
            widget.month,
            amount: parseAmount(_ctrl.text) ?? _total,
          );
          widget.store.updateBusiness();
          Navigator.pop(context, true);
        },
        child: Text(L.logIt),
      ),
    ],
  );
}

/// Logged months, newest year first, each year a list of months.
class PastRevenueCard extends StatelessWidget {
  const PastRevenueCard({super.key, required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final b = store.business;
    final ready = b.monthsToLog(DateTime.now());
    final thisYear = '${DateTime.now().year}';
    final years = <String, List<LoggedMonth>>{};
    for (final m in b.logged.reversed) {
      years.putIfAbsent(m.month.substring(0, 4), () => []).add(m);
    }
    return BizCard(
      key: const Key('biz-past'),
      title: L.pastRevenue,
      accent: c.subscriptionPurple,
      total: years[thisYear]?.fold<double>(0, (s, m) => s + m.amount),
      addKey: const Key('biz-log-month'),
      addLabel: L.logMonth,
      onAdd: () => _editLogged(context, store),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (ready.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FilledButton.tonalIcon(
                key: const Key('biz-months-ready'),
                onPressed: () => promptMonthsToLog(context, store),
                icon: const Icon(Icons.event_available_outlined),
                label: Text(L.monthsReady(ready.length)),
              ),
            ),
          if (b.logged.isEmpty) EmptyHint(L.pastRevenueEmpty),
          for (final MapEntry(key: year, value: months) in years.entries) ...[
            if (years.length > 1 || year != thisYear)
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 6, 2, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        L.yearTotal(year),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
                    ),
                    Text(
                      money(months.fold(0, (s, m) => s + m.amount)),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                  ],
                ),
              ),
            for (final m in months)
              BizPill(
                title: monthYear(DateTime.parse('${m.month}-01')),
                detail: m.jobs == 0 ? L.typedByHand : L.jobsCount(m.jobs),
                amount: money(m.amount),
                onTap: () => _editLogged(context, store, logged: m),
              ),
          ],
        ],
      ),
    );
  }
}

/// Logs a month by hand, or changes / removes a logged one.
Future<void> _editLogged(
  BuildContext context,
  ExpenseStore store, {
  LoggedMonth? logged,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: context.colors.pill,
  builder: (_) => _LoggedEditor(store: store, logged: logged),
);

class _LoggedEditor extends StatefulWidget {
  const _LoggedEditor({required this.store, this.logged});

  final ExpenseStore store;
  final LoggedMonth? logged;

  @override
  State<_LoggedEditor> createState() => _LoggedEditorState();
}

class _LoggedEditorState extends State<_LoggedEditor> {
  /// The last 24 finished months, newest first.
  late final List<DateTime> _months = () {
    final now = DateTime.now();
    return [for (var i = 1; i <= 24; i++) DateTime(now.year, now.month - i)];
  }();
  late DateTime _month = widget.logged == null
      ? _months.first
      : DateTime.parse('${widget.logged!.month}-01');
  late final _amount = TextEditingController(
    text: widget.logged == null ? '' : _plain(widget.logged!.amount),
  );
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _pickMonth(DateTime m) {
    final b = widget.store.business;
    setState(() {
      _month = m;
      final existing = b.loggedFor(monthKey(m));
      final (from, to) = periodRange(Period.month, m);
      final v = existing?.amount ?? BusinessData.sumJobs(b.jobsBetween(from, to));
      _amount.text = v == 0 ? '' : _plain(v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.store.business;
    final isNew = widget.logged == null;
    return SheetFrame(
      title: isNew ? L.logMonth : monthYear(_month),
      onSave: () {
        final v = parseAmount(_amount.text);
        if (v == null || v < 0) {
          setState(() => _error = L.enterNameAmount);
          return;
        }
        b.logMonth(_month, amount: v);
        widget.store.updateBusiness();
        Navigator.pop(context);
      },
      onDelete: isNew
          ? null
          : () {
              b.logged.remove(widget.logged);
              widget.store.updateBusiness();
              Navigator.pop(context);
            },
      children: [
        if (isNew) ...[
          DropdownButtonFormField<DateTime>(
            key: const Key('log-month-pick'),
            isExpanded: true,
            initialValue: _month,
            decoration: InputDecoration(labelText: L.month),
            items: [
              for (final m in _months)
                DropdownMenuItem(value: m, child: Text(monthYear(m))),
            ],
            onChanged: (m) => m == null ? null : _pickMonth(m),
          ),
          const SizedBox(height: 12),
        ],
        TextField(
          key: const Key('log-month-amount'),
          controller: _amount,
          autofocus: !isNew,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: _moneyInput,
          decoration: InputDecoration(
            labelText: L.amount,
            prefixText: '\$ ',
            errorText: _error,
          ),
        ),
      ],
    );
  }
}
