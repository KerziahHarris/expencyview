/// Learn tab: short, interactive money lessons in three steps
/// (plug the leaks → build a safety cushion → grow what's left).
///
/// Every card leads with a headline and a dollar example, with "Try your
/// numbers" and "Tap to learn" tucked underneath. All amounts are estimates
/// from [benchmarkDate]; nothing here names a real bank or tells anyone what
/// to buy.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'finance.dart';
import 'glossary.dart';
import 'learn_widgets.dart';
import 'store.dart';
import 'theme.dart';

/// One lesson on the path: its short name and the card that teaches it.
class _Lesson {
  const _Lesson(this.name, this.build);
  final String name;
  final Widget Function(ExpenseStore store) build;
}

/// One step of the plan and its lessons, in order.
class _Step {
  const _Step(this.title, this.goal, this.icon, this.lessons);
  final String title;
  final String goal;
  final IconData icon;
  final List<_Lesson> lessons;
}

final _path = [
  _Step(
    'Plug the leaks',
    'See what high-interest debt really costs.',
    Icons.water_drop_outlined,
    [
      _Lesson('Credit cards', (_) => _CreditCardCard()),
      _Lesson('Car loans', (_) => _CarLoanCard()),
      _Lesson('Mortgages', (_) => _MortgageCard()),
      _Lesson('Payday & pay-later', (_) => _PaydayCard()),
    ],
  ),
  _Step(
    'Build a safety cushion',
    'Keep 3–6 months of costs somewhere safe.',
    Icons.shield_outlined,
    [
      _Lesson('Rising prices', (_) => _InflationCard()),
      _Lesson('Is my bank safe?', (_) => _SafetyCard()),
      _Lesson('More than one bank', (_) => _SpreadCard()),
    ],
  ),
  _Step(
    'Grow what\'s left',
    'Let time and interest do the work.',
    Icons.trending_up,
    [
      _Lesson('Rates to look for', (_) => const _RatesCard()),
      _Lesson('Starting early', (s) => _EarlyStartCard(store: s)),
    ],
  ),
];

const _step1 = 'Step 1 · Plug the leaks';
const _step2 = 'Step 2 · Build a safety cushion';
const _step3 = 'Step 3 · Grow what\'s left';

Color _stepColor(AppColors c, int i) =>
    [c.negative, c.expenseBlue, c.savingsGreen][i];

/// Learn tab: a guided path of 3 steps, one short lesson at a time, with
/// Back / Next to move along it.
class LearnPage extends StatefulWidget {
  const LearnPage({super.key, required this.store});

  final ExpenseStore store;

  @override
  State<LearnPage> createState() => _LearnPageState();
}

class _LearnPageState extends State<LearnPage> {
  final _scroll = ScrollController();

  // Saved with the rest of the data, so the path resumes after a reload.
  int get _step => widget.store.learnStep.clamp(0, _path.length - 1);
  int get _lesson =>
      widget.store.learnLesson.clamp(0, _path[_step].lessons.length - 1);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _go(int step, int lesson) {
    setState(() => widget.store.setLearnPlace(step, lesson));
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _next() {
    if (_lesson < _path[_step].lessons.length - 1) {
      _go(_step, _lesson + 1);
    } else if (_step < _path.length - 1) {
      _go(_step + 1, 0);
    }
  }

  void _back() {
    if (_lesson > 0) {
      _go(_step, _lesson - 1);
    } else if (_step > 0) {
      _go(_step - 1, _path[_step - 1].lessons.length - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final step = _path[_step];
    final lesson = step.lessons[_lesson];
    // The lesson on screen counts as opened (saved with the next change).
    widget.store.learnSeen.add('$_step-$_lesson');
    final isFirst = _step == 0 && _lesson == 0;
    final isLast =
        _step == _path.length - 1 && _lesson == step.lessons.length - 1;
    final nextName = _lesson < step.lessons.length - 1
        ? step.lessons[_lesson + 1].name
        : (_step < _path.length - 1 ? 'Step ${_step + 2}' : '');

    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
      children: [
        Text(
          'Learn',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: c.text,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'A guided path in 3 steps, one short lesson at a time.',
          style: TextStyle(fontSize: 16, color: c.textSecondary),
        ),
        const SizedBox(height: 14),
        const EstimateBanner(),
        const SizedBox(height: 16),
        _PathMap(
          current: _step,
          seen: widget.store.learnSeen,
          onPick: (i) => _go(i, 0),
        ),
        const SizedBox(height: 16),
        _StepHeader(
          seen: widget.store.learnSeen,
          index: _step,
          step: step,
          lesson: _lesson,
          onPick: (i) => _go(_step, i),
        ),
        const SizedBox(height: 12),
        KeyedSubtree(
          key: ValueKey('lesson-$_step-$_lesson'),
          child: lesson.build(widget.store),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            if (!isFirst)
              OutlinedButton.icon(
                key: const Key('learn-back'),
                onPressed: _back,
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Back'),
              ),
            const Spacer(),
            if (!isLast)
              Flexible(
                flex: 4,
                child: FilledButton.icon(
                  key: const Key('learn-next'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _stepColor(c, _step),
                    foregroundColor: c.background,
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: _next,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(
                    'Next: $nextName',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
          ],
        ),
        if (isLast) ...[
          const SizedBox(height: 20),
          Text(
            'You finished the path. Keep going with these free resources:',
            style: TextStyle(fontSize: 16, color: c.text),
          ),
          const SizedBox(height: 8),
          const _Resources(),
        ],
      ],
    );
  }
}

/// The 3 steps as a path of connected circles. The current one is filled,
/// earlier ones show a check; tap any step to jump to it.
class _PathMap extends StatelessWidget {
  const _PathMap({
    required this.current,
    required this.seen,
    required this.onPick,
  });

  /// Lessons opened so far ("step-lesson").
  final Set<String> seen;

  final int current;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget node(int i) {
      final col = _stepColor(c, i);
      final here = i == current;
      final done = [for (var l = 0; l < _path[i].lessons.length; l++) '$i-$l']
          .every(seen.contains);
      return Expanded(
        child: Semantics(
          button: true,
          selected: here,
          label:
              'Step ${i + 1}: ${_path[i].title}${done ? ', all lessons opened' : ''}',
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => onPick(i),
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: here ? col : col.withValues(alpha: 0.15),
                        border: Border.all(color: col, width: 2),
                      ),
                      child: Icon(
                        done ? Icons.check_rounded : _path[i].icon,
                        color: here ? c.background : col,
                        size: 26,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${i + 1}. ${_path[i].title}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: here ? FontWeight.w800 : FontWeight.w600,
                        color: here ? c.text : c.textSecondary,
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

    Widget link(int i) => Padding(
      padding: const EdgeInsets.only(top: 30),
      child: Container(
        width: 18,
        height: 3,
        color: i < current ? _stepColor(c, i) : c.cardBorder,
      ),
    );

    return Material(
      color: c.section,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [node(0), link(0), node(1), link(1), node(2)],
        ),
      ),
    );
  }
}

/// "Step 2 · Build a safety cushion", its goal, and the lessons in it as
/// tappable chips (the current one highlighted).
class _StepHeader extends StatelessWidget {
  const _StepHeader({
    required this.seen,
    required this.index,
    required this.step,
    required this.lesson,
    required this.onPick,
  });

  final Set<String> seen;
  final int index;
  final _Step step;
  final int lesson;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final col = _stepColor(c, index);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Step ${index + 1} · ${step.title}',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: c.text,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${step.goal}  Lesson ${lesson + 1} of ${step.lessons.length}.',
          style: TextStyle(fontSize: 15, color: c.textSecondary),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, l) in step.lessons.indexed)
              ChoiceChip(
                label: Text('${i + 1}. ${l.name}'),
                selected: i == lesson,
                showCheckmark: false,
                avatar: i != lesson && seen.contains('$index-$i')
                    ? Icon(Icons.check_rounded, size: 18, color: col)
                    : null,
                selectedColor: col.withValues(alpha: 0.2),
                side: BorderSide(color: i == lesson ? col : c.cardBorder),
                labelStyle: TextStyle(
                  color: c.text,
                  fontWeight: i == lesson ? FontWeight.w700 : FontWeight.w500,
                ),
                onSelected: (_) => onPick(i),
              ),
          ],
        ),
      ],
    );
  }
}

String _duration(int months) {
  final y = months ~/ 12, m = months % 12;
  final parts = [
    if (y > 0) '$y year${y == 1 ? '' : 's'}',
    if (m > 0) '$m month${m == 1 ? '' : 's'}',
  ];
  return parts.isEmpty ? 'right away' : parts.join(' ');
}

String _m(double v) => money(v.roundToDouble());

// ---------------------------------------------------------------------------
// Step 1: plug the leaks
// ---------------------------------------------------------------------------

class _CreditCardCard extends StatefulWidget {
  @override
  State<_CreditCardCard> createState() => _CreditCardCardState();
}

class _CreditCardCardState extends State<_CreditCardCard> {
  final _balance = TextEditingController(text: '6659');
  final _payment = TextEditingController(text: '150');

  @override
  void dispose() {
    _balance.dispose();
    _payment.dispose();
    super.dispose();
  }

  Widget _result(double balance, double pay, {required bool main}) {
    final c = context.colors;
    final months = monthsToPayOff(balance, pay, creditCardApr.rate);
    final interest = payoffInterest(balance, pay, creditCardApr.rate);
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        months == null
            ? 'Paying ${_m(pay)} a month never pays it off: the interest '
                  'is bigger than the payment.'
            : 'Paying ${_m(pay)} a month: ${_duration(months)}, '
                  '${_m(interest!)} in interest.',
        style: TextStyle(
          fontSize: 16,
          height: 1.5,
          fontWeight: main ? FontWeight.w800 : FontWeight.w600,
          color: months == null ? c.negative : c.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final balance = parseMoney(_balance.text) ?? 0;
    final pay = parseMoney(_payment.text) ?? 0;
    return LearnCard(
      step: _step1,
      icon: Icons.credit_card,
      accent: c.negative,
      headline: 'Credit cards cost about 22% a year.',
      tryKey: const ValueKey('cc-try'),
      example: DollarLine(
        '\$224 a year',
        'in interest on a \$1,000 card balance (at ${creditCardApr.rate}%).',
        color: c.negative,
      ),
      tryIt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NumberBox(
            label: 'Card balance',
            prefix: '\$ ',
            controller: _balance,
            fieldKey: const ValueKey('cc-balance'),
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 10),
          NumberBox(
            label: 'You pay each month',
            prefix: '\$ ',
            controller: _payment,
            fieldKey: const ValueKey('cc-payment'),
            onChanged: () => setState(() {}),
          ),
          if (balance > 0 && pay > 0) ...[
            _result(balance, pay, main: true),
            _result(balance, pay * 2, main: false),
          ],
          EstimateNote('Assumes ${creditCardApr.rate}% and no new purchases.'),
        ],
      ),
      terms: const [apr, minimumPayment],
    );
  }
}

class _CarLoanCard extends StatefulWidget {
  @override
  State<_CarLoanCard> createState() => _CarLoanCardState();
}

class _CarLoanCardState extends State<_CarLoanCard> {
  final _price = TextEditingController(text: '30000');
  double _rate = usedCarApr.rate;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final price = parseMoney(_price.text) ?? 0;
    final p60 = loanPayment(price, _rate, 60),
        p72 = loanPayment(price, _rate, 72);
    final t60 = loanTotal(price, _rate, 60), t72 = loanTotal(price, _rate, 72);
    return LearnCard(
      step: _step1,
      icon: Icons.directions_car_outlined,
      accent: c.accentIndigo,
      headline: 'A lower monthly payment can cost you more.',
      example: CostBars(
        summary:
            'A \$30,000 car loan: 60 months at 6.35% costs \$35,093 in total. '
            '72 months at 11.19% costs \$41,324. 72 months at 21.62% costs '
            '\$53,786.',
        baseLabel: 'Car',
        bars: [
          for (final (rate, months) in [
            (newCarApr.rate, 60),
            (usedCarApr.rate, 72),
            (poorCreditUsedCarApr.rate, 72),
          ])
            CostBar(
              '$rate% · $months months',
              '${_m(loanPayment(30000, rate, months))} a month',
              30000,
              loanTotal(30000, rate, months) - 30000,
            ),
        ],
      ),
      tryIt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NumberBox(
            label: 'Car price (amount borrowed)',
            prefix: '\$ ',
            controller: _price,
            fieldKey: const ValueKey('car-price'),
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 12),
          RatePicker(
            presets: const [newCarApr, usedCarApr, poorCreditUsedCarApr],
            value: _rate,
            label: 'Yearly borrowing cost (APR)',
            onChanged: (v) => setState(() => _rate = v),
          ),
          if (price > 0) ...[
            const SizedBox(height: 10),
            Text(
              '60 months: ${_m(p60)} a month, ${_m(t60)} in total.\n'
              '72 months: ${_m(p72)} a month, ${_m(t72)} in total.',
              style: TextStyle(fontSize: 16, height: 1.5, color: c.text),
            ),
            const SizedBox(height: 6),
            Text(
              'The longer loan saves ${_m(p60 - p72)} a month '
              'but costs ${_m(t72 - t60)} more.',
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
                fontWeight: FontWeight.w800,
                color: c.negative,
              ),
            ),
          ],
          const EstimateNote('Taxes, title and dealer fees are not included.'),
        ],
      ),
      terms: const [loanTerm, apr, originationFee],
    );
  }
}

class _MortgageCard extends StatefulWidget {
  @override
  State<_MortgageCard> createState() => _MortgageCardState();
}

class _MortgageCardState extends State<_MortgageCard> {
  final _amount = TextEditingController(text: '300000');
  int _years = 30;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  /// (interest, toward the home) in the first year.
  static (double, double) _firstYear(double amount, double rate, int years) {
    final pay = loanPayment(amount, rate, years * 12);
    final i = rate / 100 / 12;
    var b = amount, interest = 0.0;
    for (var m = 0; m < 12; m++) {
      final int_ = b * i;
      interest += int_;
      b -= pay - int_;
    }
    return (interest, pay * 12 - interest);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final amount = parseMoney(_amount.text) ?? 0;
    final rate = _years == 30 ? mortgage30Apr.rate : mortgage15Apr.rate;
    final (interest, equity) = _firstYear(amount, rate, _years);
    final total = loanTotal(amount, rate, _years * 12);
    final (exInt, exEq) = _firstYear(300000, mortgage30Apr.rate, 30);
    return LearnCard(
      step: _step1,
      icon: Icons.house_outlined,
      accent: c.accentIndigo,
      headline: 'Early mortgage payments are mostly interest.',
      example: CostBars(
        summary:
            'On a \$300,000, 30-year mortgage at ${mortgage30Apr.rate}%, the '
            'first year pays ${_m(exInt)} in interest and only ${_m(exEq)} '
            'toward the home.',
        baseLabel: 'Toward your home',
        extraLabel: 'Interest',
        bars: [
          CostBar(
            'Year 1 of 30',
            '\$300,000 at ${mortgage30Apr.rate}%',
            exEq,
            exInt,
          ),
        ],
      ),
      tryIt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NumberBox(
            label: 'Amount borrowed',
            prefix: '\$ ',
            controller: _amount,
            fieldKey: const ValueKey('mortgage-amount'),
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 10),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: 30,
                label: Text('30 years · ${mortgage30Apr.rate}%'),
              ),
              ButtonSegment(
                value: 15,
                label: Text('15 years · ${mortgage15Apr.rate}%'),
              ),
            ],
            selected: {_years},
            onSelectionChanged: (s) => setState(() => _years = s.first),
          ),
          if (amount > 0) ...[
            const SizedBox(height: 10),
            Text(
              '${_m(loanPayment(amount, rate, _years * 12))} a month · '
              '${_m(total - amount)} interest in total.\n'
              'First year: ${_m(interest)} interest, ${_m(equity)} toward '
              'your home.',
              style: TextStyle(fontSize: 16, height: 1.5, color: c.text),
            ),
          ],
          const EstimateNote(
            'Property tax and insurance are not included. Extra payments '
            'toward the amount borrowed shorten the loan.',
          ),
        ],
      ),
      terms: const [principal, apr],
    );
  }
}

class _PaydayCard extends StatefulWidget {
  @override
  State<_PaydayCard> createState() => _PaydayCardState();
}

class _PaydayCardState extends State<_PaydayCard> {
  final _fee = TextEditingController(text: '15');
  final _days = TextEditingController(text: '14');

  @override
  void dispose() {
    _fee.dispose();
    _days.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fee = parseMoney(_fee.text) ?? 0;
    final days = (parseMoney(_days.text) ?? 0).round();
    return LearnCard(
      step: _step1,
      icon: Icons.payments_outlined,
      accent: c.negative,
      headline: 'A small fee can be a huge yearly rate.',
      example: DollarLine(
        '\$15 on \$100',
        'for two weeks sounds small, but it equals about '
            '${feeAsApr(paydayFeePer100, paydayDays).round()}% a year.',
        color: c.negative,
      ),
      tryIt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: NumberBox(
                  label: 'Fee per \$100',
                  prefix: '\$ ',
                  controller: _fee,
                  fieldKey: const ValueKey('payday-fee'),
                  onChanged: () => setState(() {}),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NumberBox(
                  label: 'For how many days',
                  controller: _days,
                  onChanged: () => setState(() {}),
                ),
              ),
            ],
          ),
          if (fee > 0 && days > 0)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'That\'s about ${feeAsApr(fee, days).round()}% a year. '
                'A credit card is about ${creditCardApr.rate.round()}%.',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  fontWeight: FontWeight.w800,
                  color: c.text,
                ),
              ),
            ),
          const EstimateNote(),
        ],
      ),
      terms: const [payday, bnpl, deferredInterest],
    );
  }
}

// ---------------------------------------------------------------------------
// Step 2: safety cushion
// ---------------------------------------------------------------------------

class _InflationCard extends StatefulWidget {
  @override
  State<_InflationCard> createState() => _InflationCardState();
}

class _InflationCardState extends State<_InflationCard> {
  final _amount = TextEditingController(text: '5000');
  double _rate = avgSavings.rate;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final amount = parseMoney(_amount.text) ?? 0;
    final (balance, change) = afterInflation(amount, _rate);
    const savers = [
      bigBankSavings,
      avgSavings,
      onlineHighRate,
      topHighRate,
      oneYearCd,
    ];
    return LearnCard(
      step: _step2,
      icon: Icons.trending_down,
      accent: c.expenseBlue,
      headline: 'Most bank savings lose value to rising prices.',
      example: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DollarLine(
            '\$5,000 → \$5,020',
            'at ${avgSavings.rate}% a year. But prices rose '
                '$inflationRate%, so it buys about \$170 less.',
          ),
          const SizedBox(height: 8),
          SignedBars(
            summary:
                'After prices rise $inflationRate%, a big bank at 0.01% '
                'loses 3.90% a year, the average bank at 0.39% loses 3.52%, '
                'online high-rate savings at 4.2% gains 0.29%, the top '
                'online rate gains 0.79%, and a 1-year CD gains 1.19%.',
            items: [
              for (final b in savers)
                ('${b.label} (${b.rate}%)', b.rate - inflationRate),
            ],
          ),
        ],
      ),
      tryIt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NumberBox(
            label: 'Your savings',
            prefix: '\$ ',
            controller: _amount,
            fieldKey: const ValueKey('inflation-amount'),
            onChanged: () => setState(() {}),
          ),
          const SizedBox(height: 12),
          RatePicker(
            presets: const [
              bigBankSavings,
              avgSavings,
              onlineHighRate,
              topHighRate,
            ],
            value: _rate,
            label: 'Yearly savings growth (APY)',
            onChanged: (v) => setState(() => _rate = v),
          ),
          if (amount > 0)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'After a year: ${_m(balance)}. In today\'s prices that '
                '${change >= 0 ? 'buys ${_m(change)} more' : 'buys ${_m(-change)} less'}.',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  fontWeight: FontWeight.w800,
                  color: change >= 0 ? c.savingsGreen : c.negative,
                ),
              ),
            ),
          const EstimateNote(
            'Assumes prices rise $inflationRate% a year; taxes not included.',
          ),
        ],
      ),
      terms: const [apy, inflation, hysa, teaserRate],
    );
  }
}

class _SafetyCard extends StatefulWidget {
  @override
  State<_SafetyCard> createState() => _SafetyCardState();
}

class _SafetyCardState extends State<_SafetyCard> {
  static const _items = [
    'My bank has government deposit protection (FDIC or NCUA)',
    'Two-step sign-in is on for my money accounts',
    'I look over my statements every month',
    'Each money account has its own password',
    'My credit is frozen (free) until I need it',
  ];
  final _done = <int>{};

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return LearnCard(
      step: _step2,
      icon: Icons.shield_outlined,
      accent: c.expenseBlue,
      headline: 'Banks are businesses, not risk-free vaults.',
      example: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const DollarLine(
            '\$250,000',
            'is how much government deposit protection covers per person, '
                'per bank, if a bank fails.',
          ),
          const SizedBox(height: 6),
          Text(
            'Your safety checklist · ${_done.length} of ${_items.length}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: c.text,
            ),
          ),
          for (final (i, item) in _items.indexed)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _done.contains(i),
              title: Text(item, style: const TextStyle(fontSize: 15)),
              onChanged: (v) =>
                  setState(() => v! ? _done.add(i) : _done.remove(i)),
            ),
        ],
      ),
      terms: const [depositProtection, creditFreeze],
    );
  }
}

class _SpreadCard extends StatefulWidget {
  @override
  State<_SpreadCard> createState() => _SpreadCardState();
}

class _SpreadCardState extends State<_SpreadCard> {
  bool _pros = true;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget bucket(IconData icon, String name, String use) => Expanded(
      child: Column(
        children: [
          Icon(icon, size: 32, color: c.expenseBlue),
          const SizedBox(height: 4),
          Text(
            name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: c.text,
            ),
          ),
          Text(
            use,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: c.textSecondary),
          ),
        ],
      ),
    );
    const pros = [
      'Earn online high-rate savings while keeping free local checking.',
      'Each bank gets its own \$250,000 of deposit protection.',
      'Backup money if one bank freezes an account or has an outage.',
      'Out of sight, out of mind: less tempting to spend savings.',
    ];
    const cons = [
      'Low balances can trigger \$5–\$8 monthly fees or lower rates.',
      'Moving money between banks takes 1–3 business days.',
      'More logins and more tax forms to keep track of.',
    ];
    return LearnCard(
      step: _step2,
      icon: Icons.account_balance_outlined,
      accent: c.expenseBlue,
      headline: 'More than one bank has pros and cons.',
      example: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              bucket(
                Icons.receipt_long_outlined,
                'Checking',
                'Local bank · bills',
              ),
              bucket(Icons.savings_outlined, 'Cushion', 'Online · high-rate'),
              bucket(Icons.trending_up, 'Long-term', 'Investing account'),
            ],
          ),
          const SizedBox(height: 12),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: true,
                icon: Icon(Icons.add),
                label: Text('Pros'),
              ),
              ButtonSegment(
                value: false,
                icon: Icon(Icons.remove),
                label: Text('Cons'),
              ),
            ],
            selected: {_pros},
            onSelectionChanged: (s) => setState(() => _pros = s.first),
          ),
          const SizedBox(height: 8),
          for (final line in _pros ? pros : cons)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _pros ? '+ ' : '− ',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: _pros ? c.savingsGreen : c.negative,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      line,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.5,
                        color: c.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      terms: const [depositProtection, hysa],
    );
  }
}

// ---------------------------------------------------------------------------
// Step 3: grow
// ---------------------------------------------------------------------------

class _RatesCard extends StatelessWidget {
  const _RatesCard();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget row(Benchmark b, bool good) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(
            good ? Icons.check_circle_outline : Icons.cancel_outlined,
            size: 20,
            color: good ? c.savingsGreen : c.negative,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(b.label, style: TextStyle(fontSize: 15, color: c.text)),
          ),
          Text(
            '${b.rate}%',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: c.text,
            ),
          ),
        ],
      ),
    );
    Widget heading(String t) => Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 6),
      child: Text(
        t,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: c.text,
        ),
      ),
    );
    return LearnCard(
      step: _step3,
      icon: Icons.percent,
      accent: c.savingsGreen,
      headline: 'Know the rates: low when you borrow, high when you save.',
      example: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading('Borrowing (lower is better)'),
          row(newCarApr, true),
          row(mortgage30Apr, true),
          row(personalLoanApr, false),
          row(creditCardApr, false),
          heading('Saving (higher is better)'),
          row(avgSavings, false),
          row(onlineHighRate, true),
          row(oneYearCd, true),
          row(stocksReal, true),
          const EstimateNote(
            'Rates change often. The stock market can also go down; 7% is a '
            'long-run average after rising prices, not a promise.',
          ),
        ],
      ),
      terms: const [apr, apy, cd],
    );
  }
}

class _EarlyStartCard extends StatefulWidget {
  const _EarlyStartCard({required this.store});

  final ExpenseStore store;

  @override
  State<_EarlyStartCard> createState() => _EarlyStartCardState();
}

class _EarlyStartCardState extends State<_EarlyStartCard> {
  late final _monthly = TextEditingController(
    text: plainNumber(_suggested(widget.store)),
  );
  final _years = TextEditingController(text: '30');
  double _rate = stocksReal.rate;

  /// 10% of the income they entered (rounded to $5), else $100.
  static double _suggested(ExpenseStore s) => s.hasIncome && !s.usesBalance
      ? math.max(5, (s.income! * 0.10 / 5).roundToDouble() * 5)
      : 100;

  @override
  void dispose() {
    _monthly.dispose();
    _years.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final monthly = parseMoney(_monthly.text) ?? 0;
    final years = (parseMoney(_years.text) ?? 0).round().clamp(1, 60);
    // Example: $100 from 25 vs $200 from 35, both to 65, at 7%.
    final early = growthByYear(
      deposit: 100,
      cadence: DepositCadence.monthly,
      ratePercent: stocksReal.rate,
      years: 40,
    );
    final late = [
      for (var i = 0; i < 10; i++) 0.0,
      ...growthByYear(
        deposit: 200,
        cadence: DepositCadence.monthly,
        ratePercent: stocksReal.rate,
        years: 30,
      ),
    ];
    final mine = growthByYear(
      deposit: monthly,
      cadence: DepositCadence.monthly,
      ratePercent: _rate,
      years: years,
    );
    final putIn = monthly * 12 * years;
    final hasIncome = widget.store.hasIncome && !widget.store.usesBalance;
    return LearnCard(
      step: _step3,
      icon: Icons.emoji_events_outlined,
      accent: c.savingsGreen,
      headline: 'Building wealth isn\'t only for the rich. Time does the work.',
      example: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DollarLine(
            '\$100 from age 25 beats \$200 from 35',
            '${_m(early.last)} vs. ${_m(late.last)} by 65, while putting in '
                '\$24,000 less.',
            color: c.savingsGreen,
          ),
          const SizedBox(height: 8),
          GrowthChart(
            summary:
                'Saving \$100 a month from age 25 grows to ${_m(early.last)} '
                'by 65. Saving \$200 a month from 35 grows to '
                '${_m(late.last)}. Both at 7% a year after rising prices.',
            series: [
              GrowthSeries(
                '\$100/mo from age 25',
                early,
                LineStyle.solid,
                bold: true,
              ),
              GrowthSeries('\$200/mo from age 35', late, LineStyle.dashed),
            ],
          ),
        ],
      ),
      tryIt: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasIncome)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'Started at 10% of your income. Change it to anything.',
                style: TextStyle(fontSize: 14, color: c.textSecondary),
              ),
            ),
          Row(
            children: [
              Expanded(
                child: NumberBox(
                  label: 'Each month',
                  prefix: '\$ ',
                  controller: _monthly,
                  fieldKey: const ValueKey('early-monthly'),
                  onChanged: () => setState(() {}),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NumberBox(
                  label: 'For how long',
                  suffix: 'years',
                  controller: _years,
                  onChanged: () => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          RatePicker(
            presets: growthPresets,
            value: _rate,
            onChanged: (v) => setState(() => _rate = v),
          ),
          if (monthly > 0) ...[
            const SizedBox(height: 10),
            Text(
              'In $years years: ${_m(mine.last)}',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: c.savingsGreen,
              ),
            ),
            Text(
              'Your money in: ${_m(putIn)} · Free growth: '
              '+${_m(math.max(0, mine.last - putIn))}',
              style: TextStyle(fontSize: 15, height: 1.5, color: c.text),
            ),
          ],
          const EstimateNote(
            'Hypothetical example. Returns are not guaranteed and can go '
            'down; taxes are not included.',
          ),
        ],
      ),
      terms: const [flatVsSnowball, apy],
    );
  }
}

// ---------------------------------------------------------------------------
// Free resources
// ---------------------------------------------------------------------------

class _Resources extends StatelessWidget {
  const _Resources();

  static const _links = [
    (
      'Investor.gov',
      'Free calculators from the SEC',
      'https://www.investor.gov/free-financial-planning-tools',
    ),
    (
      'MyMoney.gov',
      'Federal money basics',
      'https://www.mymoney.gov/federal-financial-literacy-resources',
    ),
    (
      'FDIC Money Smart',
      'Free lessons on banking and credit',
      'https://www.fdic.gov/consumer-resource-center/money-smart',
    ),
    (
      'CFPB Consumer Tools',
      'Guides on cards, car loans and mortgages',
      'https://www.consumerfinance.gov/consumer-tools/',
    ),
    (
      'Your state\'s consumer office',
      'Help and complaints (USA.gov)',
      'https://www.usa.gov/state-consumer',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.section,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Free help from the government',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: c.text,
              ),
            ),
            const SizedBox(height: 4),
            for (final (name, line, url) in _links)
              ListTile(
                contentPadding: EdgeInsets.zero,
                minTileHeight: 48,
                leading: Icon(Icons.open_in_new, color: c.expenseBlue),
                title: Text(
                  name,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: c.expenseBlue,
                    decoration: TextDecoration.underline,
                  ),
                ),
                subtitle: Text(line),
                onTap: () =>
                    launchUrl(Uri.parse(url), webOnlyWindowName: '_blank'),
              ),
          ],
        ),
      ),
    );
  }
}

/// Where the user is on the Learn path, for the wide-screen side panel:
/// (step title, lesson name, lessons opened, total lessons).
(String, String, int, int) learnProgress(ExpenseStore store) {
  final step = store.learnStep.clamp(0, _path.length - 1);
  final lessons = _path[step].lessons;
  final lesson = store.learnLesson.clamp(0, lessons.length - 1);
  final total = _path.fold<int>(0, (n, s) => n + s.lessons.length);
  return (
    'Step ${step + 1} · ${_path[step].title}',
    lessons[lesson].name,
    store.learnSeen.length.clamp(0, total),
    total,
  );
}
