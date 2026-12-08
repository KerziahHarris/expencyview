/// Calculator tab: quick, hands-on numbers for high-pressure moments
/// (at a dealership, comparing savings accounts...).
///
/// - Loan cost: monthly payment next to the full total cost.
/// - Grow savings: amount, how often, rate, years, flat vs. snowball, with a
///   solid line for your path and dotted "what-if" benchmark lines.
/// - Word lookup: plain-language meanings of money jargon.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'finance.dart';
import 'glossary.dart';
import 'learn_widgets.dart';
import 'store.dart';
import 'theme.dart';
import 'strings.dart';

enum _Tool { loan, grow, words }

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key, required this.store});

  final ExpenseStore store;

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  _Tool _tool = _Tool.loan;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        Text(
          L.tabCalculator,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: c.text,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          L.calcIntro,
          style: TextStyle(fontSize: 16, color: c.textSecondary),
        ),
        const SizedBox(height: 14),
        const EstimateBanner(),
        const SizedBox(height: 14),
        SegmentedButton<_Tool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: _Tool.loan,
              icon: Icon(Icons.request_quote_outlined),
              label: Text(L.loanCost),
            ),
            ButtonSegment(
              value: _Tool.grow,
              icon: Icon(Icons.trending_up),
              label: Text(L.growSavings),
            ),
            ButtonSegment(
              value: _Tool.words,
              icon: Icon(Icons.search),
              label: Text(L.wordLookup),
            ),
          ],
          selected: {_tool},
          onSelectionChanged: (s) => setState(() => _tool = s.first),
        ),
        const SizedBox(height: 14),
        switch (_tool) {
          _Tool.grow => _GrowTool(store: widget.store),
          _Tool.loan => const _LoanTool(),
          _Tool.words => const _WordLookup(),
        },
      ],
    );
  }
}

/// Rounded panel used for each tool.
class _Panel extends StatelessWidget {
  const _Panel({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.section,
    borderRadius: BorderRadius.circular(22),
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}

String _m(double v) => money(v.roundToDouble());

// ---------------------------------------------------------------------------
// Grow savings
// ---------------------------------------------------------------------------

class _GrowTool extends StatefulWidget {
  const _GrowTool({required this.store});

  final ExpenseStore store;

  @override
  State<_GrowTool> createState() => _GrowToolState();
}

class _GrowToolState extends State<_GrowTool> {
  late final _amount = TextEditingController(text: plainNumber(_suggested()));
  final _start = TextEditingController();
  DepositCadence _cadence = DepositCadence.monthly;
  double _rate = onlineHighRate.rate;
  double _years = 20;
  bool _compound = true;

  /// 10% of the monthly income they entered (rounded to $5), else $100.
  double _suggested() {
    final s = widget.store;
    return s.hasIncome && !s.usesBalance
        ? math.max(5, (s.income! * 0.10 / 5).roundToDouble() * 5)
        : 100;
  }

  @override
  void dispose() {
    _amount.dispose();
    _start.dispose();
    super.dispose();
  }

  List<double> _path(double rate) => growthByYear(
    deposit: parseMoney(_amount.text) ?? 0,
    cadence: _cadence,
    ratePercent: rate,
    years: _years.round(),
    start: parseMoney(_start.text) ?? 0,
    compound: _compound,
  );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final years = _years.round();
    final mine = _path(_rate);
    final putIn = totalDeposited(
      deposit: parseMoney(_amount.text) ?? 0,
      cadence: _cadence,
      years: years,
      start: parseMoney(_start.text) ?? 0,
    );
    // Dotted / dashed "what-if" lines at public benchmark rates (skipping
    // any that match the user's own rate).
    final whatIfs = [
      for (final (b, style) in [
        (onlineHighRate, LineStyle.dotted),
        (stocksReal, LineStyle.dashed),
      ])
        if (b.rate != _rate)
          GrowthSeries(
            L.whatIfRate('${b.rate}', b.label.toLowerCase()),
            _path(b.rate),
            style,
          ),
    ];
    return _Panel(
      children: [
        Row(
          children: [
            Expanded(
              flex: 3,
              child: NumberBox(
                label: L.illAdd,
                prefix: '\$ ',
                controller: _amount,
                fieldKey: const ValueKey('grow-amount'),
                onChanged: () => setState(() {}),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: NumberBox(
                label: L.alreadySaved,
                prefix: '\$ ',
                controller: _start,
                fieldKey: const ValueKey('grow-start'),
                onChanged: () => setState(() {}),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          L.howOftenAdd,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: c.text,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final d in DepositCadence.values)
              ChoiceChip(
                showCheckmark: false,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                selected: _cadence == d,
                label: Text(d.label),
                onSelected: (_) => setState(() => _cadence = d),
              ),
          ],
        ),
        const SizedBox(height: 14),
        RatePicker(
          presets: growthPresets,
          value: _rate,
          onChanged: (v) => setState(() => _rate = v),
        ),
        const SizedBox(height: 14),
        Text(
          years == 1 ? L.forOneYear : L.forYears(years),
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: c.text,
          ),
        ),
        Slider(
          key: const ValueKey('grow-years'),
          value: _years,
          min: 1,
          max: 40,
          divisions: 39,
          label: L.yearsCount(years),
          onChanged: (v) => setState(() => _years = v),
        ),
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: true,
              icon: Icon(Icons.ac_unit),
              label: Text(L.snowball),
            ),
            ButtonSegment(
              value: false,
              icon: Icon(Icons.horizontal_rule),
              label: Text(L.flat),
            ),
          ],
          selected: {_compound},
          onSelectionChanged: (s) => setState(() => _compound = s.first),
        ),
        const SizedBox(height: 18),
        Text(
          L.inYears(years, _m(mine.last)),
          key: const ValueKey('grow-result'),
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: c.savingsGreen,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(child: _Stat(L.yourMoneyIn, _m(putIn), c.text)),
            Expanded(
              child: _Stat(
                L.freeGrowth,
                '+${_m(math.max(0, mine.last - putIn))}',
                c.savingsGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        GrowthChart(
          summary: L.growSummary(
            _m(parseMoney(_amount.text) ?? 0),
            _cadence.label.toLowerCase(),
            '$_rate',
            years,
            _m(mine.last),
          ),
          series: [
            GrowthSeries(
              L.yourPlan('$_rate'),
              mine,
              LineStyle.solid,
              bold: true,
            ),
            ...whatIfs,
          ],
        ),
        EstimateNote(L.benchmarkNote),
        Expandable(
          title: L.tapToLearn(flatVsSnowball.name),
          icon: Icons.menu_book_outlined,
          child: const TermBody(flatVsSnowball),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, this.color);

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: TextStyle(fontSize: 14, color: context.colors.textSecondary),
      ),
      Text(
        value,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Loan cost
// ---------------------------------------------------------------------------

class _LoanTool extends StatefulWidget {
  const _LoanTool();

  @override
  State<_LoanTool> createState() => _LoanToolState();
}

class _LoanToolState extends State<_LoanTool> {
  final _amount = TextEditingController(text: '30000');
  double _rate = usedCarApr.rate;
  int _months = 60;

  static const _terms = [12, 24, 36, 48, 60, 72, 84];

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final amount = parseMoney(_amount.text) ?? 0;
    final pay = loanPayment(amount, _rate, _months);
    final total = loanTotal(amount, _rate, _months);
    final longer = _months + 12 <= 84 ? _months + 12 : null;
    return _Panel(
      children: [
        NumberBox(
          label: L.amountBorrow,
          prefix: '\$ ',
          controller: _amount,
          fieldKey: const ValueKey('loan-amount'),
          onChanged: () => setState(() {}),
        ),
        const SizedBox(height: 14),
        RatePicker(
          presets: loanPresets,
          value: _rate,
          label: L.apr,
          onChanged: (v) => setState(() => _rate = v),
        ),
        const SizedBox(height: 14),
        Text(
          L.loanLength,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: c.text,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in _terms)
              ChoiceChip(
                showCheckmark: false,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                selected: _months == m,
                label: Text(L.monthsShort(m)),
                onSelected: (_) => setState(() => _months = m),
              ),
          ],
        ),
        if (amount > 0) ...[
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(child: _Stat(L.eachMonth, _m(pay), c.text)),
              Expanded(child: _Stat(L.totalYouPay, _m(total), c.expenseBlue)),
            ],
          ),
          const SizedBox(height: 14),
          CostBars(
            summary: L.loanSummary(
              _m(amount),
              '$_rate',
              _months,
              _m(total),
              _m(total - amount),
            ),
            baseLabel: L.borrowed,
            bars: [
              CostBar(
                L.monthsCount(_months),
                L.aMonth(_m(pay)),
                amount,
                total - amount,
              ),
              if (longer != null)
                CostBar(
                  L.monthsCount(longer),
                  L.aMonth(_m(loanPayment(amount, _rate, longer))),
                  amount,
                  loanTotal(amount, _rate, longer) - amount,
                ),
            ],
          ),
          if (longer != null)
            Text(
              L.stretchNote(
                longer,
                _m(pay - loanPayment(amount, _rate, longer)),
                _m(loanTotal(amount, _rate, longer) - total),
              ),
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
                fontWeight: FontWeight.w800,
                color: c.text,
              ),
            ),
        ],
        EstimateNote(L.loanFeesNote),
        Expandable(
          title: L.tapToLearn(loanTerm.name),
          icon: Icons.menu_book_outlined,
          child: const TermBody(loanTerm),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Word lookup
// ---------------------------------------------------------------------------

class _WordLookup extends StatefulWidget {
  const _WordLookup();

  @override
  State<_WordLookup> createState() => _WordLookupState();
}

class _WordLookupState extends State<_WordLookup> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final q = _q.text.trim().toLowerCase();
    final hits = [
      for (final t in allTerms)
        if (q.isEmpty ||
            '${t.name} ${t.plain} ${t.aka ?? ''}'.toLowerCase().contains(q))
          t,
    ];
    return _Panel(
      children: [
        TextField(
          key: const ValueKey('word-search'),
          controller: _q,
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: L.wordHint,
            border: OutlineInputBorder(),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        if (hits.isEmpty)
          Text(L.noMatch, style: TextStyle(fontSize: 15, color: c.muted)),
        for (final t in hits)
          Builder(
            builder: (context) {
              // A single match opens by itself (the key changes so the
              // section is rebuilt open).
              final open = q.isNotEmpty && hits.length == 1;
              return Expandable(
                key: ValueKey('${t.name}-$open'),
                title: t.name,
                icon: Icons.menu_book_outlined,
                initiallyOpen: open,
                child: TermBody(t),
              );
            },
          ),
      ],
    );
  }
}
