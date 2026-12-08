/// Building blocks shared by the Learn and Calculator tabs: plain-language
/// cards, estimate warnings, money boxes, rate presets and simple charts.
///
/// Accessibility rules followed here (from the 1.4 research):
/// - one idea per card, dollar amounts before percentages;
/// - acronyms spelled out, extra detail behind "Tap to learn";
/// - never color alone: lines differ by solid / dashed / dotted, values are
///   written on the chart, and every chart has a one-sentence summary for
///   screen readers;
/// - tap targets at least 44 px, bold (not italics) for key numbers.
library;

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'finance.dart';
import 'theme.dart';

// ---------------------------------------------------------------------------
// Warnings
// ---------------------------------------------------------------------------

/// Banner at the top of Learn and Calculator.
class EstimateBanner extends StatelessWidget {
  const EstimateBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.expenseBlue.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.expenseBlue.withValues(alpha: 0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: c.expenseBlue),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'For learning only. These numbers are estimates, not '
              'financial or legal advice. Rates are $benchmarkDate and '
              'change often.',
              style: TextStyle(fontSize: 15, height: 1.5, color: c.text),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small "Estimate only" line under a result.
class EstimateNote extends StatelessWidget {
  const EstimateNote([this.extra, Key? key]) : super(key: key);

  /// e.g. "Taxes and dealer fees are not included."
  final String? extra;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, size: 16, color: c.muted),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'Estimate only.${extra == null ? '' : ' $extra'}',
              style: TextStyle(fontSize: 13, height: 1.5, color: c.muted),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Cards
// ---------------------------------------------------------------------------

/// Expanding section inside a card ("Try your numbers", "Tap to learn").
/// The whole header row is the tap target (≥ 44 px tall).
class Expandable extends StatefulWidget {
  const Expandable({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.initiallyOpen = false,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final bool initiallyOpen;

  @override
  State<Expandable> createState() => _ExpandableState();
}

class _ExpandableState extends State<Expandable> {
  late bool _open = widget.initiallyOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _open,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _open = !_open),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  Icon(widget.icon, size: 20, color: c.expenseBlue),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: c.expenseBlue,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 150),
                    child: Icon(Icons.expand_more, color: c.expenseBlue),
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.topCenter,
          child: _open
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: widget.child,
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

/// A plain-language term: name with the acronym spelled out, one sentence,
/// and a dollar example.
class Term {
  const Term(this.name, this.plain, this.example, {this.aka});

  /// e.g. "Yearly borrowing cost (APR)".
  final String name;
  final String plain;
  final String example;

  /// Other words people might search for ("annual percentage rate").
  final String? aka;
}

/// The "Tap to learn" body for a [Term].
class TermBody extends StatelessWidget {
  const TermBody(this.term, {super.key});

  final Term term;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.row,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            term.name,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            term.plain,
            style: TextStyle(fontSize: 15, height: 1.5, color: c.text),
          ),
          const SizedBox(height: 6),
          Text(
            term.example,
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              fontWeight: FontWeight.w600,
              color: c.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// 3-layer learning card: (1) headline, (2) a dollar example, then optional
/// "Try your numbers" and "Tap to learn" sections.
class LearnCard extends StatelessWidget {
  const LearnCard({
    super.key,
    required this.icon,
    required this.accent,
    required this.headline,
    required this.example,
    this.tryIt,
    this.terms = const [],
    this.step,
    this.tryKey,
  });

  /// Key for the "Try your numbers" header (tests).
  final Key? tryKey;

  final IconData icon;
  final Color accent;
  final String headline;

  /// The big dollar example (layer 2).
  final Widget example;

  /// Interactive section (optional).
  final Widget? tryIt;

  /// Plain-language terms (layer 3).
  final List<Term> terms;

  /// e.g. "Step 1 · Plug the leaks".
  final String? step;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: c.section,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (step != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    step!,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      headline,
                      style: TextStyle(
                        fontSize: 20,
                        height: 1.3,
                        fontWeight: FontWeight.w800,
                        color: c.text,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              example,
              if (tryIt != null)
                Expandable(
                  key: tryKey,
                  title: 'Try your numbers',
                  icon: Icons.tune,
                  child: tryIt!,
                ),
              for (final t in terms)
                Expandable(
                  title: 'Tap to learn: ${t.name}',
                  icon: Icons.menu_book_outlined,
                  child: TermBody(t),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Big bold dollar line with a short explanation under it.
class DollarLine extends StatelessWidget {
  const DollarLine(this.amount, this.caption, {super.key, this.color});

  final String amount;
  final String caption;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            amount,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: color ?? c.text,
            ),
          ),
          Text(
            caption,
            style: TextStyle(fontSize: 15, height: 1.5, color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Inputs
// ---------------------------------------------------------------------------

double? parseMoney(String t) =>
    double.tryParse(t.replaceAll(RegExp(r'[,\$% ]'), '').trim());

String plainNumber(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

/// Labelled number box ("$" or "%" or "years"), at least 48 px tall.
class NumberBox extends StatelessWidget {
  const NumberBox({
    super.key,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.prefix,
    this.suffix,
    this.fieldKey,
  });

  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final String? prefix;
  final String? suffix;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) => TextField(
    key: fieldKey,
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
    decoration: InputDecoration(
      labelText: label,
      prefixText: prefix,
      suffixText: suffix,
      border: const OutlineInputBorder(),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    ),
    onChanged: (_) => onChanged(),
  );
}

/// Rate presets as chips plus "My own" with a % box.
class RatePicker extends StatefulWidget {
  const RatePicker({
    super.key,
    required this.presets,
    required this.value,
    required this.onChanged,
    this.label = 'Rate per year',
  });

  final List<Benchmark> presets;
  final double value;
  final ValueChanged<double> onChanged;
  final String label;

  @override
  State<RatePicker> createState() => _RatePickerState();
}

class _RatePickerState extends State<RatePicker> {
  late final _own = TextEditingController(text: plainNumber(widget.value));
  late bool _custom = !widget.presets.any((b) => b.rate == widget.value);

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.label,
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
            for (final b in widget.presets)
              ChoiceChip(
                showCheckmark: false,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                selected: !_custom && widget.value == b.rate,
                label: Text('${plainNumber(b.rate)}% · ${b.short}'),
                onSelected: (_) {
                  setState(() => _custom = false);
                  widget.onChanged(b.rate);
                },
              ),
            ChoiceChip(
              showCheckmark: false,
              materialTapTargetSize: MaterialTapTargetSize.padded,
              selected: _custom,
              label: const Text('My own rate'),
              onSelected: (_) {
                setState(() => _custom = true);
                final v = parseMoney(_own.text);
                if (v != null) widget.onChanged(v);
              },
            ),
          ],
        ),
        if (_custom) ...[
          const SizedBox(height: 10),
          NumberBox(
            label: 'My rate',
            suffix: '% a year',
            controller: _own,
            fieldKey: const ValueKey('own-rate'),
            onChanged: () {
              final v = parseMoney(_own.text);
              if (v != null) widget.onChanged(v);
            },
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Charts
// ---------------------------------------------------------------------------

/// One horizontal bar split into "what you buy or put in" and "extra cost".
class CostBar {
  const CostBar(this.label, this.sublabel, this.base, this.extra);
  final String label;
  final String sublabel;
  final double base;
  final double extra;
}

/// Horizontal stacked bars with the total written at the end of each bar.
/// Base = solid teal, extra = orange with diagonal stripes (so it doesn't
/// rely on color alone).
class CostBars extends StatelessWidget {
  const CostBars({
    super.key,
    required this.bars,
    required this.summary,
    this.baseLabel = 'Price',
    this.extraLabel = 'Interest',
  });

  final List<CostBar> bars;
  final String summary;
  final String baseLabel;
  final String extraLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final maxTotal = bars.fold<double>(
      1,
      (m, b) => math.max(m, b.base + b.extra),
    );
    return Semantics(
      label: summary,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final b in bars)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: b.label,
                        children: [
                          TextSpan(
                            text: '  ${b.sublabel}',
                            style: TextStyle(
                              fontWeight: FontWeight.normal,
                              color: c.muted,
                            ),
                          ),
                        ],
                      ),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    LayoutBuilder(
                      builder: (context, box) {
                        final w = box.maxWidth;
                        final baseW = w * b.base / maxTotal;
                        final extraW = w * b.extra / maxTotal;
                        return SizedBox(
                          height: 22,
                          child: Row(
                            children: [
                              Container(
                                width: baseW,
                                decoration: BoxDecoration(
                                  color: c.savingsGreen,
                                  borderRadius: const BorderRadius.horizontal(
                                    left: Radius.circular(6),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: extraW,
                                height: 22,
                                child: CustomPaint(
                                  painter: _StripePainter(c.savingsGreen),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${money(b.base.roundToDouble())} '
                      '${baseLabel.toLowerCase()} + '
                      '${money(b.extra.roundToDouble())} '
                      '${extraLabel.toLowerCase()} = '
                      '${money((b.base + b.extra).roundToDouble())}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StripePainter extends CustomPainter {
  _StripePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = RRect.fromRectAndCorners(
      rect,
      topRight: const Radius.circular(6),
      bottomRight: const Radius.circular(6),
    );
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRect(rect, Paint()..color = color.withValues(alpha: 0.55));
    final p = Paint()
      ..color = color
      ..strokeWidth = 3;
    for (var x = -size.height; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), p);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StripePainter old) => old.color != color;
}

enum LineStyle { solid, dashed, dotted }

/// One line on a [GrowthChart].
class GrowthSeries {
  const GrowthSeries(this.label, this.values, this.style, {this.bold = false});
  final String label;

  /// Value at each year (index 0 = start).
  final List<double> values;
  final LineStyle style;

  /// The user's own path (drawn thicker).
  final bool bold;
}

/// Simple line chart: up to 3 lines, distinct line styles, the end value
/// written next to each line, and a text summary for screen readers.
class GrowthChart extends StatelessWidget {
  const GrowthChart({
    super.key,
    required this.series,
    required this.summary,
    this.height = 200,
  });

  final List<GrowthSeries> series;
  final String summary;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: summary,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: height,
              child: CustomPaint(
                painter: _GrowthPainter(
                  series,
                  line: c.savingsGreen,
                  grid: c.cardBorder,
                  text: c.muted,
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Key written out in words, with the end values.
            for (final s in series)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 34,
                      height: 12,
                      child: CustomPaint(
                        painter: _KeyPainter(s.style, c.savingsGreen, s.bold),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${s.label}: ${money(s.values.last.roundToDouble())}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: s.bold
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: c.text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

void _drawStyled(Canvas canvas, Path path, Paint paint, LineStyle style) {
  if (style == LineStyle.solid) {
    canvas.drawPath(path, paint);
    return;
  }
  final (dash, gap) = style == LineStyle.dashed ? (10.0, 6.0) : (2.5, 5.0);
  for (final m in path.computeMetrics()) {
    var d = 0.0;
    while (d < m.length) {
      canvas.drawPath(m.extractPath(d, math.min(d + dash, m.length)), paint);
      d += dash + gap;
    }
  }
}

class _GrowthPainter extends CustomPainter {
  _GrowthPainter(
    this.series, {
    required this.line,
    required this.grid,
    required this.text,
  });

  final List<GrowthSeries> series;
  final Color line;
  final Color grid;
  final Color text;

  @override
  void paint(Canvas canvas, Size size) {
    if (series.isEmpty || series.first.values.length < 2) return;
    final maxV = series
        .expand((s) => s.values)
        .fold<double>(1, (m, v) => math.max(m, v));
    const left = 4.0, bottom = 18.0, top = 6.0;
    final w = size.width - left;
    final h = size.height - bottom - top;
    final n = series.first.values.length - 1;

    // Baseline + year labels at start and end.
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(left, top + h),
      Offset(size.width, top + h),
      gridPaint,
    );
    void label(String s, Offset at, {bool right = false}) {
      final tp = TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(color: text, fontSize: 11),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, at - Offset(right ? tp.width : 0, 0));
    }

    label('Now', Offset(left, top + h + 3));
    label('Year $n', Offset(size.width, top + h + 3), right: true);

    for (final s in series) {
      final path = Path();
      for (var i = 0; i < s.values.length; i++) {
        final x = left + w * i / n;
        final y = top + h - h * s.values[i] / maxV;
        i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      final paint = Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = s.bold ? 3.5 : 2.2
        ..strokeCap = StrokeCap.round;
      _drawStyled(canvas, path, paint, s.style);
      final end = Offset(left + w, top + h - h * s.values.last / maxV);
      canvas.drawCircle(end, s.bold ? 4.5 : 3.5, Paint()..color = line);
    }
  }

  @override
  bool shouldRepaint(_GrowthPainter old) => true;
}

class _KeyPainter extends CustomPainter {
  _KeyPainter(this.style, this.color, this.bold);
  final LineStyle style;
  final Color color;
  final bool bold;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = bold ? 3.5 : 2.2;
    _drawStyled(
      canvas,
      Path()
        ..moveTo(0, size.height / 2)
        ..lineTo(size.width, size.height / 2),
      p,
      style,
    );
  }

  @override
  bool shouldRepaint(_KeyPainter old) => false;
}

/// Bars that go left (losing) or right (gaining) from zero, each with a
/// written "+x%" / "−x%" so the sign never depends on color.
class SignedBars extends StatelessWidget {
  const SignedBars({super.key, required this.items, required this.summary});

  /// (label, value in percent)
  final List<(String, double)> items;
  final String summary;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final maxAbs = items.fold<double>(1, (m, e) => math.max(m, e.$2.abs()));
    return Semantics(
      label: summary,
      child: ExcludeSemantics(
        child: Column(
          children: [
            for (final (label, v) in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            label,
                            style: TextStyle(fontSize: 14, color: c.text),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            '${v >= 0 ? '+' : '−'}${v.abs().toStringAsFixed(2)}% '
                            '${v >= 0 ? 'gain' : 'loss'}',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: v >= 0 ? c.savingsGreen : c.negative,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LayoutBuilder(
                      builder: (context, box) {
                        final half = box.maxWidth / 2;
                        final len = half * v.abs() / maxAbs;
                        return SizedBox(
                          height: 12,
                          child: Stack(
                            children: [
                              Positioned(
                                left: half - 1,
                                top: 0,
                                bottom: 0,
                                child: Container(width: 2, color: c.muted),
                              ),
                              Positioned(
                                left: v >= 0 ? half + 1 : half - 1 - len,
                                width: len,
                                top: 1,
                                bottom: 1,
                                child: v >= 0
                                    ? Container(
                                        decoration: BoxDecoration(
                                          color: c.savingsGreen,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                      )
                                    : ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: CustomPaint(
                                          painter: _StripePainter(c.negative),
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
