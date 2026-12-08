/// Business home, laid out like the personal home page: a "Money in" strip,
/// big profit and money-out cards, then accent-bar containers with pill rows
/// (money in, money out split into fixed / variable groups, customers,
/// prices, what-if). Editors for each live at the bottom of this file.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'business.dart';
import 'business_calendar.dart';
import 'editors.dart';
import 'home_page.dart'
    show EmptyHint, HomeSection, IncomeStrip, SummaryCard, HeaderIcon;
import 'models.dart';
import 'store.dart';
import 'strings.dart';
import 'theme.dart';
import 'tour.dart' show startBusinessTour, bizCustomersLabel;

class BusinessPage extends StatefulWidget {
  const BusinessPage({super.key, required this.store});

  final ExpenseStore store;

  @override
  State<BusinessPage> createState() => _BusinessPageState();
}

class _BusinessPageState extends State<BusinessPage> {
  Period _period = Period.month;
  DateTime _day = dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    // Once per app run: offer to log finished months of jobs.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || monthPromptShown) return;
      if (!widget.store.business.isJobs) return;
      monthPromptShown = true;
      promptMonthsToLog(context, widget.store);
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final b = store.business;
    final c = context.colors;
    final jobs = b.isJobs;
    // Per-job businesses have no quarter view on the calendar.
    final periods = [
      for (final p in Period.values)
        if (!jobs || p != Period.quarter) p,
    ];
    if (!periods.contains(_period)) _period = Period.month;
    final at = jobs ? _day : DateTime.now();
    final revenue = b.revenueFor(_period, at);
    final costs = _period.of(b.monthlyCosts);
    final profit = revenue - costs;
    final loss = profit < 0;
    final ratio = revenue == 0 ? null : costs / revenue * 100;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _NameHeader(store: store),
        const SizedBox(height: 8),
        SegmentedButton<Period>(
          key: const Key('biz-period'),
          showSelectedIcon: false,
          segments: [
            for (final p in periods)
              ButtonSegment(value: p, label: Text(periodLabel(p))),
          ],
          selected: {_period},
          onSelectionChanged: (s) => setState(() => _period = s.first),
        ),
        const SizedBox(height: 12),
        // ---- Numbers at the top, same cards as the personal home ----
        IncomeStrip(label: L.bizRevenue, amount: revenue),
        SummaryCard(
          key: const Key('biz-profit'),
          title:
              '${loss ? L.bizLoss : L.bizProfit} · ${perPeriodLower(_period)}',
          amount: profit.abs(),
          color: loss ? c.negative : c.savingsGreen,
          large: true,
          subtitle: revenue > 0
              ? L.marginLabel((profit / revenue * 100).round())
              : null,
        ),
        SummaryCard(
          title: L.bizCosts,
          amount: costs,
          color: c.expenseBlue,
          subtitle: ratio == null
              ? null
              : ratio > 100
              ? L.costToRevenueOver
              : L.costToRevenueText(ratio.round()),
        ),
        if (!jobs && _period != Period.month)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              L.bizPeriodNote,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: c.muted),
            ),
          ),

        // ---- Containers ----
        const SizedBox(height: 20),
        if (jobs) ...[
          JobsCalendarCard(
            store: store,
            period: _period,
            day: _day,
            onDay: (d) => setState(() => _day = d),
            onPeriod: (p) => setState(() => _period = p),
          ),
          const SizedBox(height: 20),
          ProductsCard(store: store),
          const SizedBox(height: 20),
          PastRevenueCard(store: store),
          const SizedBox(height: 20),
          BizLinesCard(store: store, isCost: true),
          const SizedBox(height: 20),
          BizLinesCard(store: store, isCost: false),
        ] else ...[
          ProductsCard(store: store),
          const SizedBox(height: 20),
          BizLinesCard(store: store, isCost: true),
          const SizedBox(height: 20),
          BizCustomersCard(store: store),
          const SizedBox(height: 20),
          _Estimator(business: b),
          const SizedBox(height: 20),
          BizLinesCard(store: store, isCost: false),
        ],
        const SizedBox(height: 16),
        Text(
          L.bizEstimateNote,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: c.muted),
        ),
      ],
    );
  }
}

String periodLabel(Period p) => switch (p) {
  Period.week => L.periodWeek,
  Period.month => L.periodMonth,
  Period.quarter => L.periodQuarter,
  Period.year => L.periodYear,
};

String perPeriodLower(Period p) => switch (p) {
  Period.week => L.perWeekLower,
  Period.month => L.perMonthLower,
  Period.quarter => L.perQuarterLower,
  Period.year => L.perYearLower,
};

/// "+12%" / "-3%" / "0%".
String signedPercent(double v) {
  final r = v.round();
  return '${r > 0 ? '+' : ''}$r%';
}

/// "+$120" / "-$40".
String signedMoney(double v) => '${v > 0 ? '+' : ''}${money(v)}';

/// Business container: the personal home's accent-bar section.
class BizCard extends StatelessWidget {
  const BizCard({
    super.key,
    required this.title,
    required this.accent,
    required this.child,
    this.total,
    this.onAdd,
    this.addKey,
    this.addLabel,
    this.addIcon = Icons.add,
  });

  final String title;
  final Color accent;
  final Widget child;
  final double? total;
  final VoidCallback? onAdd;
  final Key? addKey;
  final String? addLabel;
  final IconData addIcon;

  @override
  Widget build(BuildContext context) => HomeSection(
    title: title,
    accent: accent,
    total: total,
    onAdd: onAdd,
    addKey: addKey,
    addLabel: addLabel,
    addIcon: addIcon,
    children: [
      Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: child),
    ],
  );
}

/// One row, styled like the personal home's file pills.
class BizPill extends StatelessWidget {
  const BizPill({
    super.key,
    required this.title,
    required this.amount,
    this.detail,
    this.detailColor,
    this.onTap,
  });

  final String title;
  final String amount;
  final String? detail;
  final Color? detailColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: c.row,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(fontSize: 17, color: c.text),
                      ),
                      if (detail != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            detail!,
                            style: TextStyle(
                              fontSize: 12,
                              color: detailColor ?? c.muted,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  // Fills its share so the amount sits on the right edge.
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        amount,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: c.text,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Collapsible group inside a container, like a personal folder.
class _BizGroup extends StatefulWidget {
  const _BizGroup({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  State<_BizGroup> createState() => _BizGroupState();
}

class _BizGroupState extends State<_BizGroup> {
  bool _collapsed = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: !_collapsed,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() => _collapsed = !_collapsed),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    AnimatedRotation(
                      turns: _collapsed ? -0.25 : 0,
                      duration: const Duration(milliseconds: 150),
                      child: Icon(Icons.expand_more, color: c.textSecondary),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        widget.title,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: c.text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 150),
            alignment: Alignment.topCenter,
            child: _collapsed
                ? const SizedBox(width: double.infinity)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: widget.children,
                  ),
          ),
        ],
      ),
    );
  }
}

class _NameHeader extends StatelessWidget {
  const _NameHeader({required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final name = store.business.name.trim();
    return Row(
      children: [
        Icon(Icons.storefront_outlined, color: c.text, size: 26),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            name.isEmpty ? L.yourBusiness : name,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: c.text,
            ),
          ),
        ),
        HeaderIcon(
          tooltip: L.bizName,
          icon: Icons.edit_outlined,
          onTap: () => editBizName(context, store),
        ),
        const SizedBox(width: HeaderIcon.gap),
        HeaderIcon(
          key: const Key('biz-edit-setup'),
          tooltip: L.editSetup,
          icon: Icons.tune_rounded,
          onTap: () => startBusinessTour(context, store),
        ),
      ],
    );
  }
}

/// Profit (or loss) for the chosen period, with money in / out and margin.
/// Used by the wide-screen "At a glance" card.
class BizSummary extends StatelessWidget {
  const BizSummary({
    super.key,
    required this.business,
    this.period = Period.month,
    this.compact = false,
  });

  final BusinessData business;
  final Period period;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final now = DateTime.now();
    final revenue = business.revenueFor(period, now);
    final profit = business.profitFor(period, now);
    final loss = profit < 0;
    Widget row(String label, double v, Color col) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(color: c.textSecondary)),
          ),
          Text(
            money(v),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: col,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${loss ? L.bizLoss : L.bizProfit} · ${perPeriodLower(period)}',
          style: TextStyle(color: c.textSecondary),
        ),
        Text(
          money(profit.abs()),
          style: TextStyle(
            fontSize: compact ? 26 : 34,
            fontWeight: FontWeight.w800,
            color: loss ? c.negative : c.savingsGreen,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (revenue > 0)
          Text(
            L.marginLabel((profit / revenue * 100).round()),
            style: TextStyle(color: c.textSecondary),
          ),
        const SizedBox(height: 4),
        row(L.bizRevenue, revenue, c.text),
        row(L.bizCosts, period.of(business.monthlyCosts), c.expenseBlue),
      ],
    );
  }
}

String _lineAmount(BizLine l) => l.cycle == BillingCycle.monthly
    ? money(l.amount)
    : '${money(l.amount)} / ${l.cycle.short}';

/// Money in (revenue) or money out (costs) as pills; costs are split into
/// collapsible "Fixed costs" and "Variable costs" groups.
class BizLinesCard extends StatelessWidget {
  const BizLinesCard({super.key, required this.store, required this.isCost});

  final ExpenseStore store;
  final bool isCost;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final b = store.business;
    final lines = isCost ? b.costs : b.revenue;
    Widget pill(BizLine l) => BizPill(
      title: l.label,
      amount: _lineAmount(l),
      detail: l.cycle == BillingCycle.monthly
          ? null
          : L.aboutPerMonth(money(l.perMonth)),
      onTap: () => editBizLine(context, store, isCost: isCost, line: l),
    );
    final fixed = [
      for (final l in lines)
        if (l.kind == CostKind.fixed) l,
    ];
    final variable = [
      for (final l in lines)
        if (l.kind != CostKind.fixed) l,
    ];
    final productCost = isCost ? b.productCosts : 0.0;
    return BizCard(
      title: isCost ? L.bizCosts : L.otherMoneyIn,
      accent: isCost ? c.expenseBlue : c.savingsGreen,
      total: isCost ? b.monthlyCosts : b.otherRevenue,
      addKey: Key(isCost ? 'biz-add-cost' : 'biz-add-revenue'),
      onAdd: () => editBizLine(context, store, isCost: isCost),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (lines.isEmpty && productCost == 0)
            EmptyHint(isCost ? L.costsEmpty : L.otherMoneyInEmpty),
          if (!isCost) ...lines.map(pill),
          if (isCost && fixed.isNotEmpty)
            _BizGroup(
              title: '${L.fixedCosts} · ${money(b.fixedCosts)}',
              children: fixed.map(pill).toList(),
            ),
          if (isCost && (variable.isNotEmpty || productCost > 0))
            _BizGroup(
              title: '${L.variableCosts} · ${money(b.variableCosts)}',
              children: [
                if (productCost > 0)
                  BizPill(
                    title: L.productCostsLine,
                    detail: L.fromYourProducts,
                    amount: money(productCost),
                  ),
                ...variable.map(pill),
              ],
            ),
        ],
      ),
    );
  }
}

class BizCustomersCard extends StatelessWidget {
  const BizCustomersCard({super.key, required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final b = store.business;
    final now = DateTime.now();
    final thisMonth = b.counts
        .where((m) => m.month == monthKey(now))
        .firstOrNull;
    final latest = b.latestCustomerMonth;
    final change = b.customerChangePercent;
    final perCustomer = b.revenuePerCustomer;
    final avg = b.latestAvgCommission;
    final breakEven = b.breakEvenCustomers;
    return BizCard(
      title: bizCustomersLabel(b.type),
      accent: c.subscriptionPurple,
      addKey: const Key('biz-update-counts'),
      addLabel: L.updateThisMonth,
      addIcon: Icons.edit_calendar_outlined,
      onAdd: () => editCounts(context, store),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (latest == null)
            EmptyHint(L.countsEmpty)
          else ...[
            BizPill(
              title: thisMonth == null || thisMonth.customers == 0
                  ? monthYear(DateTime.parse('${latest.month}-01'))
                  : L.thisMonthShort,
              amount: '${latest.customers}',
              detail: change == null
                  ? null
                  : L.customersVsLast(signedPercent(change)),
              detailColor: change == null
                  ? null
                  : change < 0
                  ? c.negative
                  : c.savingsGreen,
            ),
            if (perCustomer != null)
              BizPill(title: L.perCustomerShort, amount: money(perCustomer)),
            if (avg != null)
              BizPill(title: L.avgCommissionShort, amount: money(avg)),
            BizPill(
              title: L.breakEvenShort,
              amount: breakEven == null ? '—' : '$breakEven',
              detail: breakEven == null
                  ? L.breakEvenNone
                  : L.breakEven(breakEven),
            ),
          ],
        ],
      ),
    );
  }
}

/// What-if: pick a number of customers and commissioned sales and see a
/// rough month.
class _Estimator extends StatefulWidget {
  const _Estimator({required this.business});

  final BusinessData business;

  @override
  State<_Estimator> createState() => _EstimatorState();
}

class _EstimatorState extends State<_Estimator> {
  double? _customers;
  double? _commissions;
  double _whatIf = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final b = widget.business;
    final latest = b.latestCustomerMonth;
    final children = <Widget>[];
    if (latest == null || b.monthlyRevenue == 0) {
      children.add(EmptyHint(L.estNeedsData));
    } else {
      final maxCustomers = (latest.customers * 2).clamp(10, 100000).toDouble();
      final customers = (_customers ?? latest.customers.toDouble()).clamp(
        0.0,
        maxCustomers,
      );
      final lastCommissions = b.counts
          .lastWhere((m) => true, orElse: () => latest)
          .commissions;
      final maxCommissions = (lastCommissions * 2).clamp(10, 10000).toDouble();
      final commissions = (_commissions ?? lastCommissions.toDouble()).clamp(
        0.0,
        maxCommissions,
      );
      final e = b.estimate(customers.round(), commissions.round());
      Widget result(String label, double v, Color col) => Expanded(
        child: Column(
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textSecondary),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                money(v.roundToDouble()),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: col,
                ),
              ),
            ),
          ],
        ),
      );
      children.addAll([
        Text(
          L.estimatorTitle,
          style: TextStyle(fontWeight: FontWeight.w600, color: c.text),
        ),
        const SizedBox(height: 6),
        Text(
          '${L.estCustomers}: ${customers.round()}',
          style: TextStyle(color: c.text),
        ),
        Slider(
          key: const Key('est-customers'),
          value: customers,
          max: maxCustomers,
          divisions: maxCustomers <= 200 ? maxCustomers.round() : null,
          label: '${customers.round()}',
          onChanged: (v) => setState(() => _customers = v),
        ),
        if (b.latestAvgCommission != null) ...[
          Text(
            '${L.estCommissions}: ${commissions.round()}',
            style: TextStyle(color: c.text),
          ),
          Slider(
            value: commissions,
            max: maxCommissions,
            divisions: maxCommissions <= 200 ? maxCommissions.round() : null,
            label: '${commissions.round()}',
            onChanged: (v) => setState(() => _commissions = v),
          ),
        ],
        Row(
          children: [
            result(L.bizRevenue, e.revenue, c.text),
            result(L.bizCosts, e.costs, c.expenseBlue),
            result(
              e.profit < 0 ? L.bizLoss : L.bizProfit,
              e.profit.abs(),
              e.profit < 0 ? c.negative : c.savingsGreen,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(L.estNote, style: TextStyle(fontSize: 13, color: c.muted)),
      ]);
    }
    if (b.monthlyRevenue > 0) {
      final newRevenue = b.revenueWithPriceChange(_whatIf);
      children.addAll([
        Divider(color: c.cardBorder, height: 24),
        Text(
          L.priceWhatIf(signedPercent(_whatIf).replaceAll('%', '')),
          style: TextStyle(fontWeight: FontWeight.w600, color: c.text),
        ),
        Slider(
          key: const Key('price-what-if'),
          value: _whatIf,
          min: -20,
          max: 20,
          divisions: 40,
          label: signedPercent(_whatIf),
          onChanged: (v) => setState(() => _whatIf = v),
        ),
        Text(
          L.priceWhatIfResult(
            money(newRevenue.roundToDouble()),
            signedMoney((newRevenue - b.monthlyRevenue).roundToDouble()),
          ),
          style: TextStyle(fontWeight: FontWeight.w600, color: c.text),
        ),
        const SizedBox(height: 4),
        Text(L.priceWhatIfNote, style: TextStyle(fontSize: 13, color: c.muted)),
      ]);
    }
    return BizCard(
      title: L.whatIfTitle,
      accent: c.accentIndigo,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// What the business sells. Per-job businesses pick these on the calendar;
/// sell-products businesses also give a cost and monthly sales for each.
class ProductsCard extends StatelessWidget {
  const ProductsCard({super.key, required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final b = store.business;
    return BizCard(
      key: const Key('biz-products'),
      title: L.productsTitle,
      accent: c.accentIndigo,
      total: b.isJobs ? null : b.productRevenue,
      addKey: const Key('biz-add-product'),
      onAdd: () => editProduct(context, store),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (b.products.isEmpty)
            EmptyHint(b.isJobs ? L.productsEmptyJobs : L.productsEmptySell),
          for (final p in b.products)
            BizPill(
              title: p.name,
              amount: money(p.currentPrice ?? 0),
              detail: !b.isJobs
                  ? L.productDetail(p.perMonth, money(p.unitCost))
                  : p.priceChangePercent == null
                  ? null
                  : L.priceSince(
                      signedPercent(p.priceChangePercent!),
                      shortDate(p.priceHistory.first.date),
                    ),
              detailColor: b.isJobs && (p.priceChangePercent ?? 0) < 0
                  ? c.negative
                  : null,
              onTap: () => editProduct(context, store, product: p),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Editors
// ---------------------------------------------------------------------------

Future<void> _sheet(BuildContext context, Widget child) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.pill,
      builder: (_) => child,
    );

final _moneyInput = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];
final _countInput = [FilteringTextInputFormatter.digitsOnly];

String _plain(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

Future<void> editBizName(BuildContext context, ExpenseStore store) =>
    _sheet(context, _NameEditor(store: store));

class _NameEditor extends StatefulWidget {
  const _NameEditor({required this.store});
  final ExpenseStore store;

  @override
  State<_NameEditor> createState() => _NameEditorState();
}

class _NameEditorState extends State<_NameEditor> {
  late final _name = TextEditingController(text: widget.store.business.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SheetFrame(
    title: L.bizName,
    onSave: () {
      widget.store.business.name = _name.text.trim();
      widget.store.updateBusiness();
      Navigator.pop(context);
    },
    children: [
      TextField(
        controller: _name,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: L.bizName),
      ),
    ],
  );
}

/// Adds or edits a money-in or money-out line.
Future<void> editBizLine(
  BuildContext context,
  ExpenseStore store, {
  required bool isCost,
  BizLine? line,
}) => _sheet(context, _LineEditor(store: store, isCost: isCost, line: line));

class _LineEditor extends StatefulWidget {
  const _LineEditor({required this.store, required this.isCost, this.line});

  final ExpenseStore store;
  final bool isCost;
  final BizLine? line;

  @override
  State<_LineEditor> createState() => _LineEditorState();
}

class _LineEditorState extends State<_LineEditor> {
  late final _label = TextEditingController(text: widget.line?.label ?? '');
  late final _amount = TextEditingController(
    text: widget.line == null ? '' : _plain(widget.line!.amount),
  );
  late BillingCycle _cycle = widget.line?.cycle ?? BillingCycle.monthly;
  late CostKind _kind = widget.line?.kind ?? CostKind.fixed;
  String? _error;

  @override
  void dispose() {
    _label.dispose();
    _amount.dispose();
    super.dispose();
  }

  List<BizLine> get _list => widget.isCost
      ? widget.store.business.costs
      : widget.store.business.revenue;

  void _save() {
    final label = _label.text.trim();
    final amount = parseAmount(_amount.text);
    if (label.isEmpty || amount == null || amount < 0) {
      setState(() => _error = L.enterNameAmount);
      return;
    }
    final l = widget.line;
    if (l == null) {
      _list.add(
        BizLine(label: label, amount: amount, cycle: _cycle, kind: _kind),
      );
    } else {
      l
        ..label = label
        ..amount = amount
        ..cycle = _cycle
        ..kind = _kind;
    }
    widget.store.updateBusiness();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.line == null;
    return SheetFrame(
      title: widget.isCost
          ? (isNew ? L.addCost : L.editCost)
          : (isNew ? L.addRevenue : L.editRevenue),
      onSave: _save,
      onDelete: isNew
          ? null
          : () {
              _list.remove(widget.line);
              widget.store.updateBusiness();
              Navigator.pop(context);
            },
      children: [
        TextField(
          key: const Key('biz-line-name'),
          controller: _label,
          autofocus: isNew,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: L.name),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('biz-line-amount'),
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: _moneyInput,
          decoration: InputDecoration(
            labelText: L.amount,
            prefixText: '\$ ',
            errorText: _error,
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<BillingCycle>(
          isExpanded: true,
          initialValue: _cycle,
          decoration: InputDecoration(labelText: L.howOften),
          items: [
            for (final c in BillingCycle.values)
              DropdownMenuItem(value: c, child: Text(c.label)),
          ],
          onChanged: (v) => setState(() => _cycle = v ?? _cycle),
        ),
        if (widget.isCost) ...[
          const SizedBox(height: 16),
          Text(L.costType, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<CostKind>(
            segments: [
              ButtonSegment(value: CostKind.fixed, label: Text(L.fixedCost)),
              ButtonSegment(
                value: CostKind.variable,
                label: Text(L.variableCost),
              ),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          const SizedBox(height: 6),
          Text(
            L.costTypeHelp,
            style: TextStyle(fontSize: 13, color: context.colors.muted),
          ),
        ],
      ],
    );
  }
}

/// "1,234.50" → 1234.5; null when it isn't a number.
double? parseAmount(String text) =>
    double.tryParse(text.replaceAll(',', '').trim());

/// Customers and commissions for the current month.
Future<void> editCounts(BuildContext context, ExpenseStore store) =>
    _sheet(context, _CountsEditor(store: store));

class _CountsEditor extends StatefulWidget {
  const _CountsEditor({required this.store});
  final ExpenseStore store;

  @override
  State<_CountsEditor> createState() => _CountsEditorState();
}

class _CountsEditorState extends State<_CountsEditor> {
  final _month = monthKey(DateTime.now());
  late final MonthCount? _existing = widget.store.business.counts
      .where((m) => m.month == _month)
      .firstOrNull;
  late final _customers = TextEditingController(
    text: _existing == null ? '' : '${_existing.customers}',
  );
  late final _commissions = TextEditingController(
    text: _existing == null ? '' : '${_existing.commissions}',
  );
  late final _total = TextEditingController(
    text: _existing == null ? '' : _plain(_existing.commissionTotal),
  );

  @override
  void dispose() {
    _customers.dispose();
    _commissions.dispose();
    _total.dispose();
    super.dispose();
  }

  void _save() {
    final m = widget.store.business.countFor(_month)
      ..customers = int.tryParse(_customers.text) ?? 0
      ..commissions = int.tryParse(_commissions.text) ?? 0
      ..commissionTotal = parseAmount(_total.text) ?? 0;
    if (m.commissions == 0) m.commissionTotal = 0;
    widget.store.updateBusiness();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => SheetFrame(
    title: L.thisMonthLabel(monthYear(DateTime.now())),
    onSave: _save,
    children: [
      TextField(
        key: const Key('counts-customers'),
        controller: _customers,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: _countInput,
        decoration: InputDecoration(labelText: L.customers),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _commissions,
        keyboardType: TextInputType.number,
        inputFormatters: _countInput,
        decoration: InputDecoration(labelText: L.commissionSales),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _total,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: _moneyInput,
        decoration: InputDecoration(
          labelText: L.commissionTotal,
          prefixText: '\$ ',
        ),
      ),
    ],
  );
}

/// Adds a product, or sets a new price (from today) / renames one.
Future<void> editProduct(
  BuildContext context,
  ExpenseStore store, {
  Product? product,
}) => _sheet(context, _ProductEditor(store: store, product: product));

class _ProductEditor extends StatefulWidget {
  const _ProductEditor({required this.store, this.product});
  final ExpenseStore store;
  final Product? product;

  @override
  State<_ProductEditor> createState() => _ProductEditorState();
}

class _ProductEditorState extends State<_ProductEditor> {
  late final _name = TextEditingController(text: widget.product?.name ?? '');
  late final _price = TextEditingController(
    text: widget.product?.currentPrice == null
        ? ''
        : _plain(widget.product!.currentPrice!),
  );
  late final _cost = TextEditingController(
    text: (widget.product?.unitCost ?? 0) == 0
        ? ''
        : _plain(widget.product!.unitCost),
  );
  late final _sold = TextEditingController(
    text: (widget.product?.perMonth ?? 0) == 0
        ? ''
        : '${widget.product!.perMonth}',
  );
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _cost.dispose();
    _sold.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final price = parseAmount(_price.text);
    if (name.isEmpty || price == null || price < 0) {
      setState(() => _error = L.enterNameAmount);
      return;
    }
    var p = widget.product;
    if (p == null) {
      p = Product(name: name, prices: [PricePoint(DateTime.now(), price)]);
      widget.store.business.products.add(p);
    }
    p.name = name;
    if (price != p.currentPrice) p.setPrice(DateTime.now(), price);
    p
      ..unitCost = parseAmount(_cost.text) ?? 0
      ..perMonth = int.tryParse(_sold.text.trim()) ?? 0;
    widget.store.updateBusiness();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.product == null;
    return SheetFrame(
      title: isNew ? L.addProduct : widget.product!.name,
      onSave: _save,
      onDelete: isNew
          ? null
          : () {
              widget.store.business.products.remove(widget.product);
              widget.store.updateBusiness();
              Navigator.pop(context);
            },
      children: [
        TextField(
          controller: _name,
          autofocus: isNew,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: L.productName),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _price,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: _moneyInput,
          decoration: InputDecoration(
            labelText: isNew ? L.price : L.newPrice,
            prefixText: '\$ ',
            errorText: _error,
          ),
        ),
        if (!widget.store.business.isJobs) ...[
          const SizedBox(height: 12),
          TextField(
            key: const Key('product-cost'),
            controller: _cost,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: _moneyInput,
            decoration: InputDecoration(
              labelText: L.unitCost,
              prefixText: '\$ ',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('product-sold'),
            controller: _sold,
            keyboardType: TextInputType.number,
            inputFormatters: _countInput,
            decoration: InputDecoration(labelText: L.soldPerMonth),
          ),
        ],
      ],
    );
  }
}
