import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'budget_page.dart';
import 'calculator_page.dart';
import 'chart_page.dart';
import 'learn_page.dart';
import 'page_chrome.dart';
import 'home_page.dart';
import 'settings_page.dart';
import 'store.dart';
import 'theme.dart';
import 'welcome.dart';
import 'wide_layout.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await ExpenseStore.load();
  runApp(ExpenseApp(store: store));
}

class ExpenseApp extends StatelessWidget {
  const ExpenseApp({super.key, required this.store});

  final ExpenseStore store;

  // Themes are built once, not on every rebuild.
  static final _light = buildTheme(Brightness.light);
  static final _dark = buildTheme(Brightness.dark);
  static final _lightHigh = buildTheme(Brightness.light, highContrast: true);
  static final _darkHigh = buildTheme(Brightness.dark, highContrast: true);

  @override
  Widget build(BuildContext context) {
    // Rebuilds only when dark mode, text size or contrast change (not on
    // every edit).
    return ValueListenableBuilder<(bool, double, bool)>(
      valueListenable: store.appearance,
      builder: (context, look, _) {
        final colors = look.$3
            ? (look.$1 ? AppColors.darkHigh : AppColors.lightHigh)
            : (look.$1 ? AppColors.dark : AppColors.light);
        setPageColor(colors.background);
        return MaterialApp(
          title: 'ExpencyView',
          debugShowCheckedModeBanner: false,
          theme: look.$3 ? _lightHigh : _light,
          darkTheme: look.$3 ? _darkHigh : _dark,
          themeMode: look.$1 ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) =>
              UiScale(textScale: look.$2, child: child!),
          home: AppShell(store: store),
        );
      },
    );
  }
}

/// Draws the whole app (pages, sheets, dialogs) at [kUiScale] of its normal
/// size, like zooming a web page out, so it fits small screens better.
class UiScale extends StatelessWidget {
  const UiScale({super.key, required this.child, this.textScale = 1});

  final Widget child;

  /// Accessibility text size on top of the whole-app zoom.
  final double textScale;

  @override
  Widget build(BuildContext context) {
    const s = kUiScale;
    final mq = MediaQuery.of(context);
    final size = mq.size / s;
    return MediaQuery(
      data: mq.copyWith(
        size: size,
        padding: mq.padding / s,
        viewPadding: mq.viewPadding / s,
        viewInsets: mq.viewInsets / s,
        devicePixelRatio: mq.devicePixelRatio * s,
        textScaler: TextScaler.linear(mq.textScaler.scale(1) * textScale),
      ),
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: size.width,
          maxWidth: size.width,
          minHeight: size.height,
          maxHeight: size.height,
          child: Transform.scale(
            scale: s,
            alignment: Alignment.topLeft,
            child: child,
          ),
        ),
      ),
    );
  }
}

enum AppTab {
  home('Home', Icons.home_rounded),
  chart('Chart', Icons.pie_chart_rounded),
  budget('Budget', Icons.receipt_long_rounded),
  calculator('Calculator', Icons.calculate_outlined),
  learn('Learn', Icons.lightbulb_outline_rounded);

  const AppTab(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Top bar with the settings gear, the current page, and — once income is
/// entered — small Home / Chart (/ Budget) buttons at the bottom.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.store});

  final ExpenseStore store;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  /// The selected tab. A notifier (not setState) so swiping only redraws
  /// the footer buttons, not every page.
  final _tab = ValueNotifier(AppTab.home);
  Timer? _expiryTimer;
  bool _welcomeOpen = false;

  /// Shows the one-time update pop-up for an existing user, once the
  /// current frame is drawn. (New users get the full welcome screen.)
  void _maybeWelcome(ExpenseStore store) {
    if (_welcomeOpen || !store.needsUpdateNotice) return;
    _welcomeOpen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      _goTo(AppTab.home, animate: false);
      await showUpdateNotice(context, store, onLearnTour: _learnTour);
      _welcomeOpen = false;
    });
  }

  /// Short tour of what 1.4 added, for people who already did the budget
  /// tour: moves to each new tab and explains it in a card at the bottom.
  Future<void> _learnTour() async {
    const stops = [
      (
        AppTab.learn,
        Icons.lightbulb_outline_rounded,
        'Learn: a guided path',
        'Three steps: plug the leaks, build a safety cushion, then grow what\'s '
            'left. Tap a step at the top to jump to it.',
      ),
      (
        AppTab.learn,
        Icons.arrow_forward_rounded,
        'One lesson at a time',
        'Each lesson shows a real dollar example. Open "Try your numbers" to '
            'use your own, then tap Next to keep going.',
      ),
      (
        AppTab.calculator,
        Icons.calculate_outlined,
        'Calculator',
        'Check what a loan really costs before you sign, see how savings '
            'grow, or look up a money word.',
      ),
      (
        AppTab.home,
        Icons.swipe,
        'Swipe to move around',
        'Swipe left or right to change pages. Everything here is an '
            'estimate for learning, not financial advice.',
      ),
    ];
    for (final (i, (tab, icon, title, text)) in stops.indexed) {
      if (!mounted) return;
      _goTo(tab);
      final last = i == stops.length - 1;
      final go = await showModalBottomSheet<bool>(
        context: context,
        backgroundColor: context.colors.pill,
        barrierColor: Colors.black26,
        isDismissible: false,
        enableDrag: false,
        builder: (ctx) {
          final c = ctx.colors;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(icon, color: c.expenseBlue, size: 28),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: c.text,
                          ),
                        ),
                      ),
                      Text(
                        '${i + 1} of ${stops.length}',
                        style: TextStyle(color: c.muted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    text,
                    style: TextStyle(fontSize: 16, height: 1.4, color: c.text),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Skip'),
                      ),
                      const Spacer(),
                      FilledButton(
                        key: const Key('learn-tour-next'),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(last ? 'Done' : 'Next'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
      if (go != true) break;
    }
    if (mounted) _goTo(AppTab.home);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Items with a "remove after" date clear themselves once that day arrives,
    // even if the app stays open past midnight.
    _expiryTimer = Timer.periodic(
      const Duration(minutes: 15),
      (_) => widget.store.purgeExpired(),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) widget.store.purgeExpired();
    // Leaving the app (tab hidden, app switched, closed): save right away.
    if (state != AppLifecycleState.resumed) widget.store.saveNow();
  }

  @override
  void dispose() {
    _expiryTimer?.cancel();
    _pages?.dispose();
    _tab.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Tabs that currently exist: Chart needs income (and is a side panel on
  /// wide screens); Budget also needs the Estimated Budget setting.
  List<AppTab> _tabs(ExpenseStore store, {bool wide = false}) => [
    if (store.hasIncome && store.showRecommended) AppTab.budget,
    AppTab.home,
    if (store.hasIncome && !wide) AppTab.chart,
    AppTab.calculator,
    AppTab.learn,
  ];

  // Swiping left / right moves between the tabs.
  PageController? _pages;
  String _pagesFor = '';

  PageController _controllerFor(List<AppTab> tabs, AppTab tab) {
    final sig = tabs.map((t) => t.name).join(',');
    if (_pages == null || sig != _pagesFor) {
      // The set of tabs changed (e.g. income was added): start a fresh
      // controller on the current tab.
      final old = _pages;
      WidgetsBinding.instance.addPostFrameCallback((_) => old?.dispose());
      _pages = PageController(initialPage: tabs.indexOf(tab));
      _pagesFor = sig;
    }
    return _pages!;
  }

  List<AppTab> _current = const [];

  void _goTo(AppTab t, {bool animate = true}) {
    _tab.value = t;
    final i = _current.indexOf(t);
    final pages = _pages;
    if (i < 0 || pages == null || !pages.hasClients) return;
    if (animate) {
      pages.animateToPage(
        i,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    } else {
      pages.jumpToPage(i);
    }
  }

  Widget _page(AppTab t, ExpenseStore store) => switch (t) {
    AppTab.home => HomePage(store: store),
    AppTab.chart => ChartPage(store: store),
    AppTab.budget => BudgetPage(store: store),
    AppTab.learn => LearnPage(store: store),
    AppTab.calculator => CalculatorPage(store: store),
  };

  /// Phones: just the pages. Wide screens: the pages in a centered column,
  /// helpful cards on the left and the chart on the right.
  Widget _body({
    required bool wide,
    required ExpenseStore store,
    required Widget pages,
  }) {
    if (!wide) return pages;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.topRight,
            child: SizedBox(
              width: 340,
              child: RepaintBoundary(
                child: InfoPanel(
                  store: store,
                  openLearn: () => _goTo(AppTab.learn),
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 680, child: pages),
        Expanded(
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 380,
              child: RepaintBoundary(child: ChartPanel(store: store)),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        // First time (or after "Clear all data"): the welcome screen.
        if (!store.seenWelcome) return WelcomeScreen(store: store);
        _maybeWelcome(store);
        final wide = MediaQuery.sizeOf(context).width >= kWideBreakpoint;
        final tabs = _current = _tabs(store, wide: wide);
        final tab = tabs.contains(_tab.value) ? _tab.value : AppTab.home;
        if (tab != _tab.value) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _tab.value = tab);
        }
        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 48,
            actions: [
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(Icons.settings_outlined, size: 30),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => SettingsPage(store: store),
                  ),
                ),
              ),
            ],
          ),
          body: _body(
            wide: wide,
            store: store,
            pages: PageView(
              controller: _controllerFor(tabs, tab),
              onPageChanged: (i) => _tab.value = tabs[i],
              children: [
                for (final t in tabs)
                  _KeepAlive(key: ValueKey(t), child: _page(t, store)),
              ],
            ),
          ),
          bottomNavigationBar: ValueListenableBuilder<AppTab>(
            valueListenable: _tab,
            builder: (context, current, _) => _BottomBar(
              tabs: tabs,
              current: tabs.contains(current) ? current : AppTab.home,
              onSelect: _goTo,
            ),
          ),
        );
      },
    );
  }
}

/// Keeps a tab's page built (and its scroll position / inputs) after it is
/// swiped away, so going back is instant instead of rebuilding it; its own
/// repaint layer keeps scrolling one page from redrawing the others.
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({super.key, required this.child});
  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RepaintBoundary(child: widget.child);
  }
}

/// Compact footer: small round buttons, no background bar.
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.tabs,
    required this.current,
    required this.onSelect,
  });

  final List<AppTab> tabs;
  final AppTab current;
  final ValueChanged<AppTab> onSelect;

  @override
  Widget build(BuildContext context) {
    Widget roundButton(AppTab tab) {
      final selected = tab == current;
      return Tooltip(
        message: tab.label,
        child: Semantics(
          label: tab.label,
          button: true,
          selected: selected,
          child: GestureDetector(
            onTap: () => onSelect(tab),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 51,
              height: 51,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected
                    ? context.colors.homeButton
                    : context.colors.pill,
              ),
              child: Icon(
                tab.icon,
                size: 29,
                color: selected
                    ? context.colors.onHomeButton
                    : context.colors.textSecondary,
              ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final (i, t) in tabs.indexed) ...[
              if (i > 0) const SizedBox(width: 18),
              roundButton(t),
            ],
          ],
        ),
      ),
    );
  }
}
