import 'package:material_ui/material_ui.dart';

import 'business.dart';
import 'demo.dart';
import 'language_picker.dart';
import 'tour.dart';
import 'store.dart';
import 'theme.dart';
import 'strings.dart';

/// First-time welcome: a full screen (not a pop-up, so it can't be tapped
/// away by mistake). Pick a language, then how the app will be used; each
/// choice starts the matching guided setup. Or try the demo first.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.store});

  final ExpenseStore store;

  /// Sets the mode and starts its setup: the budget tour, the business
  /// setup, or both in a row. "Back to the 3 choices" on a setup's first
  /// step returns here; the welcome only closes once a setup was finished
  /// or left.
  Future<void> _choose(BuildContext context, AppMode mode) async {
    store.setMode(mode);
    if (mode != AppMode.business) {
      final r = await startTour(context, store, fromWelcome: true);
      if (r == tourChangeChoice || !context.mounted) return;
    }
    if (mode != AppMode.personal) {
      final r = await startBusinessTour(context, store, fromWelcome: true);
      if (r == tourChangeChoice) return;
    }
    store.markWelcomeSeen();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const LanguagePicker(),
                  const SizedBox(height: 20),
                  Center(
                    child: Container(
                      width: 96,
                      height: 96,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            c.expenseBlue.withValues(alpha: 0.25),
                            c.savingsGreen.withValues(alpha: 0.18),
                          ],
                        ),
                      ),
                      child: Image.asset(
                        'assets/icon/logo_mark.png',
                        color: c.text,
                        semanticLabel: L.logoLabel,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    L.welcomeTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: c.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    L.welcomeTagline,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, color: c.textSecondary),
                  ),
                  const SizedBox(height: 24),
                  Semantics(
                    header: true,
                    child: Text(
                      L.welcomeHowUse,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: c.text,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    L.welcomePickIntro,
                    style: TextStyle(fontSize: 15, color: c.textSecondary),
                  ),
                  const SizedBox(height: 14),
                  ModeChoice(
                    key: const Key('mode-personal'),
                    icon: Icons.person_outline_rounded,
                    title: L.modePersonal,
                    text: L.modePersonalText,
                    onTap: () => _choose(context, AppMode.personal),
                  ),
                  const SizedBox(height: 12),
                  ModeChoice(
                    key: const Key('mode-business'),
                    icon: Icons.storefront_outlined,
                    title: L.modeBusiness,
                    text: L.modeBusinessText,
                    onTap: () => _choose(context, AppMode.business),
                  ),
                  const SizedBox(height: 12),
                  ModeChoice(
                    key: const Key('mode-both'),
                    icon: Icons.join_inner_rounded,
                    title: L.modeBoth,
                    text: L.modeBothText,
                    onTap: () => _choose(context, AppMode.both),
                  ),
                  const SizedBox(height: 18),
                  TextButton.icon(
                    key: const Key('welcome-demo'),
                    onPressed: () => openDemoIntro(context),
                    icon: const Icon(Icons.play_lesson_outlined),
                    label: Text(L.tryDemoLink, textAlign: TextAlign.center),
                  ),
                  TextButton(
                    onPressed: store.markWelcomeSeen,
                    child: Text(L.skipForNow),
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

/// A large, tappable card describing one way to use the app.
class ModeChoice extends StatelessWidget {
  const ModeChoice({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String title;
  final String text;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: c.section,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? c.expenseBlue : Colors.transparent,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: c.expenseBlue.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 28, color: c.text),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: c.text,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        text,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.35,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.chevron_right_rounded,
                  color: selected ? c.expenseBlue : c.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Are you sure?" before erasing everything; then back to home, where the
/// welcome pop-up greets the (now new) user again.
Future<void> confirmClearAllData(
  BuildContext context,
  ExpenseStore store,
) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(L.clearAllDataQ),
      content: Text(L.clearAllDataText),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(L.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: ctx.colors.negative,
            foregroundColor: ctx.colors.onHomeButton,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(L.clearEverything),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;
  Navigator.of(context).popUntil((r) => r.isFirst);
  await store.clearAllData();
}

/// One-time pop-up for existing users after an update: take a tour, start
/// fresh like a new user, or skip. People who already did the budget tour
/// are offered the shorter Learn tour instead; [onLearnTour] runs it.
Future<void> showUpdateNotice(
  BuildContext context,
  ExpenseStore store, {
  Future<void> Function()? onLearnTour,
}) async {
  final didTour = store.tourDone;
  final choice = await showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _UpdateDialog(
      didTour: didTour,
      offerBusiness: store.mode == AppMode.personal,
    ),
  );
  store.markUpdateSeen();
  if (!context.mounted) return;
  switch (choice) {
    case 'tour':
      await startTour(context, store);
    case 'learn':
      await onLearnTour?.call();
    case 'business':
      // Keep their personal side and add the business one next to it.
      store.setMode(AppMode.both);
      await startBusinessTour(context, store);
    case 'fresh':
      await confirmClearAllData(context, store);
  }
}

class _UpdateDialog extends StatelessWidget {
  const _UpdateDialog({required this.didTour, required this.offerBusiness});

  /// Personal-only users get an "Add a business" button.
  final bool offerBusiness;

  /// Already did the budget tour: offer the Learn tour, not that one again.
  final bool didTour;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget point(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: c.expenseBlue),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 14, height: 1.35, color: c.text),
            ),
          ),
        ],
      ),
    );

    return Dialog(
      backgroundColor: c.pill,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                L.appUpdated,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                L.whatsNewInVersion(noticeVersion),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: c.muted),
              ),
              Center(
                child: TextButton.icon(
                  onPressed: () => showWhatsNew(context),
                  icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                  label: Text(L.whatsNewQ),
                ),
              ),
              const SizedBox(height: 8),
              point(Icons.storefront_outlined, L.updateBusiness),
              point(Icons.translate_rounded, L.updateSpanish),
              point(Icons.play_circle_outline_rounded, L.updateDemo),
              point(Icons.unfold_less_rounded, L.updatePanels),
              const SizedBox(height: 12),
              if (offerBusiness) ...[
                FilledButton.icon(
                  key: const Key('update-add-business'),
                  onPressed: () => Navigator.pop(context, 'business'),
                  icon: const Icon(Icons.add_business_outlined),
                  label: Text(L.addBusiness),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              // Learn is hidden in Spanish, so no Learn tour there.
              if (didTour && L.isSpanish)
                const SizedBox.shrink()
              else if (didTour)
                FilledButton.tonalIcon(
                  onPressed: () => Navigator.pop(context, 'learn'),
                  icon: const Icon(Icons.lightbulb_outline_rounded),
                  label: Text(L.takeLearnTour),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                )
              else
                FilledButton.tonalIcon(
                  onPressed: () => Navigator.pop(context, 'tour'),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(L.tryNewTour),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context, 'fresh'),
                icon: const Icon(Icons.restart_alt),
                label: Text(L.startFresh),
                style: OutlinedButton.styleFrom(
                  foregroundColor: c.negative,
                  side: BorderSide(color: c.negative.withValues(alpha: 0.5)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => Navigator.pop(context, 'later'),
                child: Text(L.maybeLater),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Plain-language list of what this version added (Settings → App Info and
/// the update pop-up).
Future<void> showWhatsNew(BuildContext context) => showDialog<void>(
  context: context,
  builder: (ctx) {
    final c = ctx.colors;
    Widget item(IconData icon, String title, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: c.expenseBlue.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: c.text),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.35,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return Dialog(
      backgroundColor: c.pill,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 4),
              child: Text(
                L.whatsNewIn(appVersion),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: c.text,
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: Column(
                  children: [
                    item(
                      Icons.storefront_outlined,
                      L.newBizTitle,
                      L.newBizText,
                    ),
                    item(
                      Icons.translate_rounded,
                      L.newSpanishTitle,
                      L.newSpanishText,
                    ),
                    item(
                      Icons.play_circle_outline_rounded,
                      L.newDemoTitle,
                      L.newDemoText,
                    ),
                    item(
                      Icons.unfold_less_rounded,
                      L.newPanelsTitle,
                      L.newPanelsText,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(L.gotIt),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  },
);
