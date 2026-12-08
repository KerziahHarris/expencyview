/// Demo mode: an intro that explains the benefits, the permanent "Demo
/// Mode" header with an exit button, and animated pointers that show the
/// main parts of the app. The demo store lives in memory only (see
/// ExpenseStore.demo), so real data is never read into it or written over.
library;

import 'package:material_ui/material_ui.dart';

import 'app_controls.dart';
import 'strings.dart';
import 'theme.dart';

/// Opens the benefits intro; "Start the demo" switches to sample data.
Future<void> openDemoIntro(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const DemoIntroPage()));

class DemoIntroPage extends StatelessWidget {
  const DemoIntroPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget benefit(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: c.expenseBlue.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 22, color: c.text),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                text,
                style: TextStyle(fontSize: 16, height: 1.4, color: c.text),
              ),
            ),
          ),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            children: [
              Icon(Icons.play_lesson_outlined, size: 56, color: c.expenseBlue),
              const SizedBox(height: 12),
              Text(
                L.demoIntroTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: c.text,
                ),
              ),
              const SizedBox(height: 24),
              benefit(Icons.visibility_outlined, L.demoBenefit1),
              benefit(Icons.touch_app_outlined, L.demoBenefit2),
              benefit(Icons.lock_outline_rounded, L.demoBenefit3),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('demo-start'),
                onPressed: () => AppControls.maybeOf(context)?.enterDemo(),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(L.demoStart),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Permanent header shown above every screen while in demo mode.
class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key, required this.onExit, this.exitKey});

  final VoidCallback onExit;

  /// Lets the pointers find the exit button.
  final GlobalKey? exitKey;

  @override
  Widget build(BuildContext context) {
    // Fixed light amber in every theme: black text on it is about 14:1.
    return Material(
      color: const Color(0xFFFFD180),
      child: SafeArea(
        bottom: false,
        child: Semantics(
          container: true,
          liveRegion: true,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
            child: Row(
              children: [
                const Icon(Icons.science_outlined, color: Colors.black),
                const SizedBox(width: 8),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: L.demoBanner,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        TextSpan(text: '  ·  ${L.demoBannerSub}'),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, color: Colors.black),
                  ),
                ),
                FilledButton.icon(
                  key: exitKey ?? const Key('demo-exit'),
                  onPressed: onExit,
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: Text(L.exitDemo),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    visualDensity: VisualDensity.compact,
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

/// One pointer: what it points at and what it says.
class CoachStep {
  const CoachStep(this.target, this.text);
  final GlobalKey target;
  final String text;
}

/// Shows [steps] one at a time over the app: a dimmed screen, a bouncing
/// arrow at the target and a caption with Next / Got it.
Future<void> showCoachMarks(BuildContext context, List<CoachStep> steps) {
  final live = steps.where((s) => s.target.currentContext != null).toList();
  if (live.isEmpty) return Future.value();
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierDismissible: false,
      pageBuilder: (_, _, _) => _Coach(steps: live),
      transitionsBuilder: (_, a, _, child) =>
          FadeTransition(opacity: a, child: child),
    ),
  );
}

class _Coach extends StatefulWidget {
  const _Coach({required this.steps});
  final List<CoachStep> steps;

  @override
  State<_Coach> createState() => _CoachState();
}

class _CoachState extends State<_Coach> with SingleTickerProviderStateMixin {
  int _i = 0;
  late final _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  /// The target's box in this overlay's own coordinates (the app is zoomed,
  /// so global positions are converted back).
  Rect? _targetRect() {
    final target =
        widget.steps[_i].target.currentContext?.findRenderObject()
            as RenderBox?;
    final me = context.findRenderObject() as RenderBox?;
    if (target == null || me == null || !target.attached) return null;
    final topLeft = me.globalToLocal(target.localToGlobal(Offset.zero));
    final bottomRight = me.globalToLocal(
      target.localToGlobal(target.size.bottomRight(Offset.zero)),
    );
    return Rect.fromPoints(topLeft, bottomRight);
  }

  void _next() {
    if (_i + 1 >= widget.steps.length) {
      Navigator.pop(context);
    } else {
      setState(() => _i++);
    }
  }

  @override
  void initState() {
    super.initState();
    // Positions are known after the first layout.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final last = _i == widget.steps.length - 1;
    return LayoutBuilder(
      builder: (context, box) {
        final rect = _targetRect();
        // Arrow and caption go on the side with more room. A target that
        // fills most of the screen (like the page) gets the arrow just
        // inside its top edge and the caption in the middle.
        final spaceBelow = rect == null ? 0.0 : box.maxHeight - rect.bottom;
        final spaceAbove = rect?.top ?? 0.0;
        final below = spaceBelow >= spaceAbove;
        final fits = (below ? spaceBelow : spaceAbove) >= 240;
        final caption = Container(
          constraints: const BoxConstraints(maxWidth: 380),
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
          decoration: BoxDecoration(
            color: c.pill,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.steps[_i].text,
                style: TextStyle(fontSize: 17, height: 1.4, color: c.text),
              ),
              // Wraps onto two lines when the text is large or long.
              OverflowBar(
                alignment: MainAxisAlignment.spaceBetween,
                overflowAlignment: OverflowBarAlignment.end,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      L.stepOf(_i + 1, widget.steps.length),
                      style: TextStyle(color: c.muted),
                    ),
                  ),
                  if (!last)
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(L.skip),
                    ),
                  FilledButton(
                    key: const Key('coach-next'),
                    onPressed: _next,
                    child: Text(last ? L.gotIt : L.next),
                  ),
                ],
              ),
            ],
          ),
        );
        return Material(
          type: MaterialType.transparency,
          child: Stack(
            children: [
              const Positioned.fill(
                child: ModalBarrier(color: Colors.black54, dismissible: false),
              ),
              if (rect != null)
                Positioned.fromRect(
                  rect: rect.inflate(6),
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: c.savingsGreen, width: 3),
                      ),
                    ),
                  ),
                ),
              if (rect != null)
                AnimatedBuilder(
                  animation: _bounce,
                  builder: (_, _) {
                    final shift =
                        10 * Curves.easeInOut.transform(_bounce.value);
                    return Positioned(
                      left: (rect.center.dx - 22).clamp(0, box.maxWidth - 44),
                      top: !fits
                          ? rect.top + 12 + shift
                          : below
                          ? rect.bottom + 10 + shift
                          : rect.top - 54 - shift,
                      child: Icon(
                        below || !fits
                            ? Icons.arrow_upward_rounded
                            : Icons.arrow_downward_rounded,
                        size: 44,
                        color: c.savingsGreen,
                      ),
                    );
                  },
                ),
              if (rect == null || !fits)
                Center(child: caption)
              else
                Positioned(
                  left: 16,
                  right: 16,
                  top: below ? rect.bottom + 70 : null,
                  bottom: below ? null : box.maxHeight - rect.top + 70,
                  child: Center(child: caption),
                ),
            ],
          ),
        );
      },
    );
  }
}
