import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_controls.dart';
import 'backup_page.dart';
import 'budget_page.dart';
import 'business.dart';
import 'business_page.dart';
import 'compare_page.dart';
import 'demo.dart';
import 'device_prefs.dart';
import 'feedback_page.dart' show feedbackShareUrl;
import 'share.dart';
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
import 'strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final device = await DevicePrefs.load();
  final store = await ExpenseStore.load();
  runApp(ExpenseApp(store: store, device: device));
}

class ExpenseApp extends StatefulWidget {
  ExpenseApp({super.key, required this.store, DevicePrefs? device})
    : device = device ?? DevicePrefs.memory();

  /// The user's real data. Demo mode shows a separate in-memory store and
  /// never changes this one.
  final ExpenseStore store;
  final DevicePrefs device;

  @override
  State<ExpenseApp> createState() => _ExpenseAppState();
}

class _ExpenseAppState extends State<ExpenseApp> {
  // Themes are built once, not on every rebuild.
  static final _light = buildTheme(Brightness.light);
  static final _dark = buildTheme(Brightness.dark);
  static final _lightHigh = buildTheme(Brightness.light, highContrast: true);
  static final _darkHigh = buildTheme(Brightness.dark, highContrast: true);

  ExpenseStore? _demo;
  final _exitKey = GlobalKey();

  ExpenseStore get _active => _demo ?? widget.store;

  void _enterDemo() {
    widget.store.saveNow();
    setState(() => _demo = ExpenseStore.demo(lookFrom: widget.store));
  }

  void _exitDemo() {
    final old = _demo;
    setState(() => _demo = null);
    WidgetsBinding.instance.addPostFrameCallback((_) => old?.dispose());
  }

  /// Every screen reads its text when it builds, so a language change
  /// rebuilds the whole tree in place (open pages stay open).
  void _setLanguage(AppLanguage lang) {
    widget.device.setLanguage(lang);
    void rebuild(Element e) {
      e.markNeedsBuild();
      e.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final store = _active;
    return AppControls(
      device: widget.device,
      inDemo: _demo != null,
      enterDemo: _enterDemo,
      exitDemo: _exitDemo,
      setLanguage: _setLanguage,
      // Rebuilds only when dark mode, text size or contrast change (not on
      // every edit).
      child: ValueListenableBuilder<(bool, double, bool)>(
        valueListenable: store.appearance,
        builder: (context, look, _) {
          final colors = look.$3
              ? (look.$1 ? AppColors.darkHigh : AppColors.lightHigh)
              : (look.$1 ? AppColors.dark : AppColors.light);
          setPageColor(colors.background);
          return MaterialApp(
            // A new app (fresh pages) when switching between real and
            // demo data, so nothing from one shows in the other.
            key: ObjectKey(store),
            title: L.appName,
            debugShowCheckedModeBanner: false,
            theme: look.$3 ? _lightHigh : _light,
            darkTheme: look.$3 ? _darkHigh : _dark,
            themeMode: look.$1 ? ThemeMode.dark : ThemeMode.light,
            builder: (context, child) => UiScale(
              textScale: look.$2,
              child: _demo == null
                  ? child!
                  : Column(
                      children: [
                        DemoBanner(onExit: _exitDemo, exitKey: _exitKey),
                        Expanded(
                          child: MediaQuery.removePadding(
                            context: context,
                            removeTop: true,
                            child: child!,
                          ),
                        ),
                      ],
                    ),
            ),
            home: AppShell(store: store, demoExitKey: _exitKey),
          );
        },
      ),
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
  home(Icons.home_rounded),
  business(Icons.storefront_rounded),
  compare(Icons.compare_arrows_rounded),
  chart(Icons.pie_chart_rounded),
  budget(Icons.receipt_long_rounded),
  calculator(Icons.calculate_outlined),
  learn(Icons.lightbulb_outline_rounded);

  const AppTab(this.icon);
  final IconData icon;

  String get label => switch (this) {
    home => L.tabHome,
    business => L.tabBusiness,
    compare => L.tabCompare,
    chart => L.tabChart,
    budget => L.tabBudget,
    calculator => L.tabCalculator,
    learn => L.tabLearn,
  };
}

/// Top bar with the settings gear, the current page, and — once income is
/// entered — small Home / Chart (/ Budget) buttons at the bottom.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.store, this.demoExitKey});

  final ExpenseStore store;

  /// The demo header's exit button (for the demo pointers).
  final GlobalKey? demoExitKey;

  /// Tests that walk through the welcome turn the first-run pointers off
  /// (their bouncing animation never settles).
  static bool firstRunPointers = true;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  /// The selected tab. A notifier (not setState) so swiping only redraws
  /// the footer buttons, not every page.
  final _tab = ValueNotifier(AppTab.home);
  Timer? _expiryTimer;
  bool _welcomeOpen = false;

  // Targets for the demo pointers.
  final _settingsKey = GlobalKey();
  final _pagesKey = GlobalKey();
  final _footerKey = GlobalKey();
  final _businessTabKey = GlobalKey();
  final _menuKey = GlobalKey();
  bool _pointersShown = false;
  bool _reviewShown = false;

  /// Set while the welcome screen shows, so first-time users get the
  /// pointers once they're in the app.
  bool _sawWelcome = false;

  List<CoachStep> _pointerSteps({required bool withExit}) => [
    CoachStep(_pagesKey, L.demoPointTotals),
    CoachStep(_footerKey, L.demoPointTabs),
    CoachStep(_businessTabKey, L.demoPointBiz),
    // Only there when some tabs don't fit the footer.
    CoachStep(_menuKey, L.demoPointMenu),
    CoachStep(_settingsKey, L.demoPointSettings),
    if (withExit && widget.demoExitKey != null)
      CoachStep(widget.demoExitKey!, L.demoPointExit),
  ];

  /// First-time users, once: the demo's pointers (without "exit demo"),
  /// after the welcome and any setup tour have closed.
  void _maybeFirstRunPointers(ExpenseStore store) {
    if (!_sawWelcome || _pointersShown || store.isDemo) return;
    if (!AppShell.firstRunPointers) return;
    _pointersShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Wait until the tour (or any pop-up) on top has closed.
      while (mounted && !(ModalRoute.of(context)?.isCurrent ?? true)) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
      await showCoachMarks(context, _pointerSteps(withExit: false));
    });
  }

  /// In demo mode, once: point out the main parts of the app.
  void _maybeDemoPointers(ExpenseStore store) {
    if (!store.isDemo || _pointersShown) return;
    _pointersShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Let the page settle first.
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (!mounted) return;
      await showCoachMarks(context, _pointerSteps(withExit: true));
    });
  }

  /// After a few visits, once: ask for a review. Answering or closing it
  /// turns it off for good. Never in demo mode.
  void _maybeReviewPrompt(ExpenseStore store) {
    final device = AppControls.maybeOf(context)?.device;
    if (_reviewShown || store.isDemo || device == null) return;
    if (!device.showReviewPrompt) return;
    _reviewShown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      void close() {
        device.dismissReview();
        messenger.hideCurrentMaterialBanner();
      }

      messenger.showMaterialBanner(
        MaterialBanner(
          key: const Key('review-prompt'),
          backgroundColor: context.colors.pill,
          leading: const Icon(Icons.rate_review_outlined),
          content: Text('${L.reviewTitle} ${L.reviewText}'),
          actions: [
            TextButton(onPressed: close, child: Text(L.reviewNo)),
            FilledButton(
              onPressed: () {
                close();
                launchUrl(
                  Uri.parse(feedbackShareUrl),
                  webOnlyWindowName: '_blank',
                );
              },
              child: Text(L.reviewYes),
            ),
          ],
        ),
      );
    });
  }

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
    final stops = [
      (
        AppTab.learn,
        Icons.lightbulb_outline_rounded,
        L.learnTourPathTitle,
        L.learnTourPathText,
      ),
      (
        AppTab.learn,
        Icons.arrow_forward_rounded,
        L.learnTourLessonTitle,
        L.learnTourLessonText,
      ),
      (
        AppTab.calculator,
        Icons.calculate_outlined,
        L.tabCalculator,
        L.learnTourCalcText,
      ),
      (AppTab.home, Icons.swipe, L.learnTourSwipeTitle, L.learnTourSwipeText),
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
                        L.stepOf(i + 1, stops.length),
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
                        child: Text(L.skip),
                      ),
                      const Spacer(),
                      FilledButton(
                        key: const Key('learn-tour-next'),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(last ? L.done : L.next),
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

  /// Tabs that currently exist, by mode:
  /// - Personal: Budget (with income + the Estimated Budget setting), Home,
  ///   Chart (with income; a side panel on wide screens), Calculator, Learn.
  /// - Business: Compare takes Budget's place and Home is the business.
  /// - Both: personal tabs plus Business and Compare tabs.
  /// Learn is English-only, so it's hidden in Spanish.
  List<AppTab> _tabs(ExpenseStore store, {bool wide = false}) {
    final personal = store.showsPersonal;
    return [
      if (!personal) AppTab.compare,
      if (personal && store.hasIncome && store.showRecommended) AppTab.budget,
      AppTab.home,
      if (store.mode == AppMode.both) AppTab.business,
      if (personal && store.hasIncome && !wide) AppTab.chart,
      // Most-used first: when there are too many for the footer, the last
      // ones move into "More".
      if (store.mode == AppMode.both) AppTab.compare,
      AppTab.calculator,
      if (!L.isSpanish) AppTab.learn,
    ];
  }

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
    AppTab.home =>
      store.showsPersonal ? HomePage(store: store) : BusinessPage(store: store),
    AppTab.business => BusinessPage(store: store),
    AppTab.compare => ComparePage(store: store),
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
        if (!store.seenWelcome) {
          _sawWelcome = true;
          return WelcomeScreen(store: store);
        }
        _maybeWelcome(store);
        final wide = MediaQuery.sizeOf(context).width >= kWideBreakpoint;
        final tabs = _current = _tabs(store, wide: wide);
        final tab = tabs.contains(_tab.value) ? _tab.value : AppTab.home;
        if (tab != _tab.value) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _tab.value = tab);
        }
        _maybeDemoPointers(store);
        _maybeFirstRunPointers(store);
        _maybeReviewPrompt(store);
        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 48,
            actions: [
              if (_BottomBar.menuTabs(tabs).isNotEmpty)
                ValueListenableBuilder<AppTab>(
                  valueListenable: _tab,
                  builder: (context, current, _) => _TabMenu(
                    key: _menuKey,
                    tabs: _BottomBar.menuTabs(tabs),
                    current: current,
                    onSelect: _goTo,
                  ),
                ),
              IconButton(
                key: const Key('share-app'),
                tooltip: L.shareApp,
                icon: const Icon(Icons.ios_share_rounded, size: 26),
                onPressed: () => shareApp(context),
              ),
              IconButton(
                key: _settingsKey,
                tooltip: L.settings,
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
            pages: Column(
              children: [
                if (store.loadProblem != null) _LoadProblem(store: store),
                Expanded(
                  child: KeyedSubtree(
                    key: _pagesKey,
                    child: PageView(
                      controller: _controllerFor(tabs, tab),
                      onPageChanged: (i) => _tab.value = tabs[i],
                      children: [
                        for (final (i, t) in tabs.indexed)
                          _KeepAlive(
                            key: ValueKey(t),
                            // Only the tab on screen and its neighbours (seen
                            // mid-swipe) rebuild when data changes; the rest
                            // catch up when they come close.
                            child: ValueListenableBuilder<AppTab>(
                              valueListenable: _tab,
                              child: _page(t, store),
                              builder: (context, current, page) => _Frozen(
                                active:
                                    (i - tabs.indexOf(current)).abs() <= 1 ||
                                    !tabs.contains(current),
                                child: page!,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: ValueListenableBuilder<AppTab>(
            valueListenable: _tab,
            builder: (context, current, _) => _BottomBar(
              key: _footerKey,
              businessKey: _businessTabKey,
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

/// Shows [child], but while not [active] keeps showing the widget it had,
/// so Flutter skips rebuilding that whole page.
class _Frozen extends StatefulWidget {
  const _Frozen({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  State<_Frozen> createState() => _FrozenState();
}

class _FrozenState extends State<_Frozen> {
  Widget? _shown;

  @override
  Widget build(BuildContext context) {
    if (widget.active || _shown == null) _shown = widget.child;
    return _shown!;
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
    super.key,
    this.businessKey,
    required this.tabs,
    required this.current,
    required this.onSelect,
  });

  final List<AppTab> tabs;
  final AppTab current;
  final ValueChanged<AppTab> onSelect;

  /// Put on the Business button (for the demo pointers).
  final GlobalKey? businessKey;

  /// Only these live in the footer (Personal, Business, Calculator); every
  /// other tab is in the menu at the top right.
  static const _footer = {AppTab.home, AppTab.business, AppTab.calculator};

  static List<AppTab> footerTabs(List<AppTab> tabs) =>
      [for (final t in tabs) if (_footer.contains(t)) t];

  static List<AppTab> menuTabs(List<AppTab> tabs) =>
      [for (final t in tabs) if (!_footer.contains(t)) t];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final shown = footerTabs(tabs);
    const size = 54.0;
    const gap = 22.0;
    Widget roundButton(AppTab tab) {
      final selected = tab == current;
      return Tooltip(
        key: tab == AppTab.business ? businessKey : null,
        message: tab.label,
        child: Semantics(
          label: tab.label,
          button: true,
          selected: selected,
          excludeSemantics: true,
          child: GestureDetector(
            onTap: () => onSelect(tab),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? c.homeButton : c.pill,
              ),
              child: Icon(
                tab.icon,
                size: 30,
                color: selected ? c.onHomeButton : c.textSecondary,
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
            for (final (i, t) in shown.indexed) ...[
              if (i > 0) SizedBox(width: gap),
              roundButton(t),
            ],
          ],
        ),
      ),
    );
  }
}

/// Top-right drop-down with the tabs that don't fit in the footer. Its
/// icon turns into the open tab's icon (highlighted) when that tab is one
/// of them.
class _TabMenu extends StatelessWidget {
  const _TabMenu({
    super.key,
    required this.tabs,
    required this.current,
    required this.onSelect,
  });

  final List<AppTab> tabs;
  final AppTab current;
  final ValueChanged<AppTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final inMenu = tabs.contains(current);
    return PopupMenuButton<AppTab>(
      key: const Key('tab-menu'),
      tooltip: inMenu ? '${L.moreTabs}: ${current.label}' : L.moreTabs,
      color: c.pill,
      position: PopupMenuPosition.under,
      onSelected: onSelect,
      icon: inMenu
          ? Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: c.homeButton,
                shape: BoxShape.circle,
              ),
              child: Icon(current.icon, size: 22, color: c.onHomeButton),
            )
          : const Icon(Icons.apps_rounded, size: 28),
      itemBuilder: (_) => [
        for (final t in tabs)
          PopupMenuItem(
            key: Key('menu-${t.name}'),
            value: t,
            child: Row(
              children: [
                Icon(t.icon, color: c.text),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    t.label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: t == current
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: c.text,
                    ),
                  ),
                ),
                if (t == current) Icon(Icons.check, color: c.text),
              ],
            ),
          ),
      ],
    );
  }
}

/// Shown when the saved data couldn't be opened: nothing is saved over it,
/// and a backup can be restored.
class _LoadProblem extends StatelessWidget {
  const _LoadProblem({required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.negative.withValues(alpha: 0.15),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: c.text),
            const SizedBox(width: 8),
            Expanded(
              child: Text(store.loadProblem!, style: TextStyle(color: c.text)),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BackupPage(store: store),
                ),
              ),
              child: Text(L.restoreBackup),
            ),
          ],
        ),
      ),
    );
  }
}

/// Opens the share sheet, or copies the link where there is none.
Future<void> shareApp(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final shared = await shareLink(L.appName, L.shareText, appUrl);
  if (shared) return;
  await Clipboard.setData(const ClipboardData(text: appUrl));
  messenger.showSnackBar(SnackBar(content: Text(L.linkCopied)));
}
