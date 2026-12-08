/// Wide screens (laptops, desktops, tablets in landscape): the current page
/// in the middle, with helpful panels on each side.
///
/// - Left: money at a glance, Learn progress, and a money word of the day.
/// - Right: "Where your money goes" chart (so Chart leaves the footer).
library;

import 'package:material_ui/material_ui.dart';

import 'device_prefs.dart';

import 'business.dart';
import 'business_page.dart';
import 'chart_page.dart';
import 'glossary.dart';
import 'learn_page.dart';
import 'learn_widgets.dart';
import 'store.dart';
import 'theme.dart';
import 'strings.dart';

/// Width (after the app's zoom) from which the side panels appear.
const double kWideBreakpoint = 1280;

/// Left-hand panel of small helpful cards.
class InfoPanel extends StatelessWidget {
  const InfoPanel({super.key, required this.store, required this.openLearn});

  final ExpenseStore store;
  final VoidCallback openLearn;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 24),
      children: [
        // Shows what this user tracks: personal, business, or both.
        if (store.showsPersonal) ...[
          _Glance(store: store),
          const SizedBox(height: 16),
        ],
        if (store.showsBusiness) ...[
          _BizGlance(store: store),
          const SizedBox(height: 16),
        ],
        // Learn is English-only (hidden in Spanish).
        if (!L.isSpanish) ...[
          _LearnProgress(store: store, onOpen: openLearn),
          const SizedBox(height: 16),
          const _WordOfDay(),
        ],
      ],
    );
  }
}

/// Right-hand panel: the chart, or a hint when there's no income yet.
class ChartPanel extends StatelessWidget {
  const ChartPanel({super.key, required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    if (!store.showsPersonal) return _BizCostsPanel(store: store);
    if (store.hasIncome) return ChartPage(store: store);
    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 8, 20, 24),
      children: [
        _Card(
          id: "chart",
          icon: Icons.pie_chart_outline_rounded,
          title: L.whereMoneyGoes,
          child: Text(
            L.wideChartHint,
            style: TextStyle(fontSize: 15, color: context.colors.textSecondary),
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.id,
    required this.icon,
    required this.title,
    required this.child,
  });

  /// Stable id for remembering whether the panel is minimized.
  final String id;
  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ValueListenableBuilder<Set<String>>(
      valueListenable: DevicePrefs.collapsedPanels,
      builder: (context, collapsed, _) {
        final isCollapsed = collapsed.contains(id);
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          decoration: BoxDecoration(
            color: c.section,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(icon, size: 22, color: c.expenseBlue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    key: Key('panel-toggle-$id'),
                    tooltip: isCollapsed ? L.expand : L.minimize,
                    color: c.muted,
                    icon: AnimatedRotation(
                      turns: isCollapsed ? 0.5 : 0,
                      duration: const Duration(milliseconds: 150),
                      child: const Icon(Icons.expand_less_rounded),
                    ),
                    onPressed: () => DevicePrefs.togglePanel(id),
                  ),
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 150),
                alignment: Alignment.topCenter,
                child: isCollapsed
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(0, 4, 8, 8),
                        child: child,
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// How much of the income is used, as a bar plus three numbers.
class _Glance extends StatelessWidget {
  const _Glance({required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (!store.hasIncome) {
      return _Card(
          id: "glance",
        icon: Icons.insights_outlined,
        title: L.atAGlance,
        child: Text(
          L.glanceNoIncome,
          style: TextStyle(fontSize: 15, color: c.textSecondary),
        ),
      );
    }
    final income = store.income!;
    final used = store.incomeUsed;
    final share = (used / income).clamp(0.0, 1.0);
    final pct = (used / income * 100).round();
    final left = store.whatsLeft;
    Widget line(String label, double v, Color col) => Padding(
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
    return _Card(
          id: "glance",
      icon: Icons.insights_outlined,
      title: L.atAGlance,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            store.usesBalance ? L.balanceUsed(pct) : L.incomeUsed(pct),
            style: TextStyle(fontSize: 15, color: c.text),
          ),
          const SizedBox(height: 8),
          Semantics(
            label: L.percentUsedLabel(pct),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: share,
                minHeight: 12,
                color: pct > 100 ? c.negative : c.expenseBlue,
                backgroundColor: c.row,
              ),
            ),
          ),
          const SizedBox(height: 6),
          line(L.expenses, store.expenseTotal, c.expenseBlue),
          line(L.savingEachMonth, store.savingsTotal, c.savingsGreen),
          line(
            store.usesBalance ? L.left : L.leftThisMonth,
            left,
            left < 0 ? c.negative : c.savingsGreen,
          ),
          if (!store.usesBalance)
            line(L.leftEachWeek, store.whatsLeftWeekly, c.textSecondary),
        ],
      ),
    );
  }
}

/// Where the user is on the Learn path, with a button to continue.
class _LearnProgress extends StatelessWidget {
  const _LearnProgress({required this.store, required this.onOpen});

  final ExpenseStore store;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (step, lesson, seen, total) = learnProgress(store);
    return _Card(
          id: "learn",
      icon: Icons.lightbulb_outline_rounded,
      title: L.keepLearning,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(step, style: TextStyle(color: c.textSecondary)),
          const SizedBox(height: 2),
          Text(
            lesson,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < total; i++)
                Expanded(
                  child: Container(
                    height: 6,
                    margin: const EdgeInsets.only(right: 3),
                    decoration: BoxDecoration(
                      color: i < seen ? c.savingsGreen : c.row,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            L.lessonsOpened(seen, total),
            style: TextStyle(fontSize: 13, color: c.muted),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            key: const Key('wide-open-learn'),
            onPressed: onOpen,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(seen == 0 ? L.startLearning : L.continueLabel),
          ),
        ],
      ),
    );
  }
}

/// One plain-language money word, changing each day.
class _WordOfDay extends StatelessWidget {
  const _WordOfDay();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final day = now.difference(DateTime(now.year)).inDays;
    final term = allTerms[day % allTerms.length];
    return _Card(
          id: "word",
      icon: Icons.menu_book_outlined,
      title: L.wordOfDay,
      child: TermBody(term),
    );
  }
}

/// Business at a glance: this month's profit, money in and out, and the
/// cost-to-revenue ratio.
class _BizGlance extends StatelessWidget {
  const _BizGlance({required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final b = store.business;
    final name = b.name.trim();
    final title = store.showsPersonal
        ? (name.isEmpty ? L.yourBusiness : name)
        : L.atAGlance;
    if (b.monthlyRevenue == 0 && b.monthlyCosts == 0) {
      return _Card(
          id: "bizGlance",
        icon: Icons.storefront_outlined,
        title: title,
        child: Text(
          L.glanceBizEmpty,
          style: TextStyle(fontSize: 15, color: c.textSecondary),
        ),
      );
    }
    final ratio = b.costToRevenuePercent;
    final change = b.customerChangePercent;
    return _Card(
          id: "bizGlance",
      icon: Icons.storefront_outlined,
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BizSummary(business: b, compact: true),
          if (ratio != null) ...[
            const SizedBox(height: 8),
            Text(
              '${L.costToRevenue}: ${ratio.round()}%',
              style: TextStyle(
                color: ratio > 100 ? c.negative : c.textSecondary,
              ),
            ),
          ],
          if (change != null)
            Text(
              L.customersVsLast(signedPercent(change)),
              style: TextStyle(color: c.textSecondary),
            ),
          if (store.payFromBusiness > 0)
            Text(
              L.payFromBusiness(money(store.payFromBusiness)),
              style: TextStyle(color: c.textSecondary),
            ),
        ],
      ),
    );
  }
}

/// Business-only right panel: where the money goes out, biggest first.
class _BizCostsPanel extends StatelessWidget {
  const _BizCostsPanel({required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final b = store.business;
    final costs = [...b.costs]
      ..sort((x, y) => y.perMonth.compareTo(x.perMonth));
    final total = b.monthlyCosts;
    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 8, 20, 24),
      children: [
        _Card(
          id: "bizCosts",
          icon: Icons.pie_chart_outline_rounded,
          title: '${L.bizCosts} · ${money(total)}',
          child: costs.isEmpty
              ? Text(L.costsEmpty, style: TextStyle(color: c.textSecondary))
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final l in costs) ...[
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l.label,
                              style: TextStyle(color: c.text),
                            ),
                          ),
                          Text(
                            money(l.perMonth.roundToDouble()),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: c.text,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: total == 0 ? 0 : l.perMonth / total,
                          minHeight: 8,
                          color: l.kind == CostKind.fixed
                              ? c.expenseBlue
                              : c.accentIndigo,
                          backgroundColor: c.row,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Text(
                      '${L.fixedCost}: ${money(b.fixedCosts.roundToDouble())} · '
                      '${L.variableCost}: ${money(b.variableCosts.roundToDouble())}',
                      style: TextStyle(fontSize: 13, color: c.textSecondary),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
