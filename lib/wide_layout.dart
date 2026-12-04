/// Wide screens (laptops, desktops, tablets in landscape): the current page
/// in the middle, with helpful panels on each side.
///
/// - Left: money at a glance, Learn progress, and a money word of the day.
/// - Right: "Where your money goes" chart (so Chart leaves the footer).
library;

import 'package:material_ui/material_ui.dart';

import 'chart_page.dart';
import 'glossary.dart';
import 'learn_page.dart';
import 'learn_widgets.dart';
import 'store.dart';
import 'theme.dart';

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
        _Glance(store: store),
        const SizedBox(height: 16),
        _LearnProgress(store: store, onOpen: openLearn),
        const SizedBox(height: 16),
        const _WordOfDay(),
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
    if (store.hasIncome) return ChartPage(store: store);
    return ListView(
      padding: const EdgeInsets.fromLTRB(8, 8, 20, 24),
      children: [
        _Card(
          icon: Icons.pie_chart_outline_rounded,
          title: 'Where your money goes',
          child: Text(
            'Add your income in Settings to see a chart of where it goes.',
            style: TextStyle(fontSize: 15, color: context.colors.textSecondary),
          ),
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.icon, required this.title, required this.child});

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(16),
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
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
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
        icon: Icons.insights_outlined,
        title: 'At a glance',
        child: Text(
          'Add your income in Settings to see how much is used and left.',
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
      icon: Icons.insights_outlined,
      title: 'At a glance',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '$pct% of your ${store.usesBalance ? 'balance' : 'income'} is used',
            style: TextStyle(fontSize: 15, color: c.text),
          ),
          const SizedBox(height: 8),
          Semantics(
            label: '$pct percent used',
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
          line('Expenses', store.expenseTotal, c.expenseBlue),
          line('Saving each month', store.savingsTotal, c.savingsGreen),
          line(
            store.usesBalance ? 'Left' : 'Left this month',
            left,
            left < 0 ? c.negative : c.leftAmber,
          ),
          if (!store.usesBalance)
            line('Left each week', store.whatsLeftWeekly, c.textSecondary),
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
      icon: Icons.lightbulb_outline_rounded,
      title: 'Keep learning',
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
            '$seen of $total lessons opened',
            style: TextStyle(fontSize: 13, color: c.muted),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            key: const Key('wide-open-learn'),
            onPressed: onOpen,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(seen == 0 ? 'Start learning' : 'Continue'),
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
      icon: Icons.menu_book_outlined,
      title: 'Money word of the day',
      child: TermBody(term),
    );
  }
}
