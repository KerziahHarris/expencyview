import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:expensive/business.dart';
import 'package:expensive/main.dart';
import 'package:expensive/store.dart';
import 'package:expensive/strings.dart';

import 'tabs.dart';

/// Spanish text runs longer than English: every screen must still fit a
/// 320pt-wide phone at 200% text without overflow errors.

void main() {
  setUp(() => AppShell.firstRunPointers = false);
  tearDown(() => L.lang = AppLanguage.en);

  for (final mode in AppMode.values) {
    testWidgets('Spanish, 320pt, 200% text: ${mode.name}', (tester) async {
      tester.view.physicalSize = const Size(960, 2076);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      L.lang = AppLanguage.es;
      // The demo's sample data in a normal store (no demo pointers).
      final store = ExpenseStore.memory()
        ..loadForTest(ExpenseStore.demo().toJsonForTest())
        ..setMode(mode)
        ..showRecommended = true
        ..textScale = 2.0;
      await tester.pumpWidget(ExpenseApp(store: store));
      await tester.pumpAndSettle();

      final tabs = [
        L.tabBudget,
        L.tabCompare,
        L.tabHome,
        L.tabBusiness,
        L.tabChart,
        L.tabCalculator,
      ];
      var visited = 0;
      for (final label in tabs) {
        if (!await hasTab(tester, label)) continue;
        await openTab(tester, label);
        visited++;
      }
      expect(visited, greaterThanOrEqualTo(3));
      expect(await hasTab(tester, L.tabLearn), isFalse);
      await tester.tap(find.byTooltip(L.settings));
      await tester.pumpAndSettle();
      expect(find.text(L.howYouUse), findsOneWidget);
    });
  }

  testWidgets('Spanish, 320pt, 200% text: welcome, demo intro, editors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(960, 2076);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    L.lang = AppLanguage.es;
    final store = ExpenseStore.memory()
      ..seenWelcome = false
      ..textScale = 2.0;
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text(L.welcomeHowUse), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('welcome-demo')));
    await tester.tap(find.byKey(const Key('welcome-demo')));
    await tester.pumpAndSettle();
    expect(find.text(L.demoIntroTitle), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Business setup: every step of the tour, then the editors.
    await tester.ensureVisible(find.byKey(const Key('mode-business')));
    await tester.tap(find.byKey(const Key('mode-business')));
    await tester.pumpAndSettle();
    // ignore: avoid_print
    print('DBG A ${tester.takeException()}');
    expect(find.byKey(const Key('tour-change-choice')), findsOneWidget);
    for (var i = 0; i < 12; i++) {
      final next = find.byKey(const Key('tour-next'));
      if (next.evaluate().isEmpty) break;
      await tester.ensureVisible(next);
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
    expect(store.seenWelcome, isTrue);
    await tester.scrollUntilVisible(
      find.byKey(const Key('biz-add-revenue')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    // It's the last card: bring it to the middle, clear of the footer.
    await Scrollable.ensureVisible(
      tester.element(find.byKey(const Key('biz-add-revenue'))),
      alignment: 0.4,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('biz-add-revenue')));
    await tester.pumpAndSettle();
    expect(find.text(L.addRevenue), findsWidgets);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    // Money out sits above "Other money in": scroll back up to it.
    await tester.scrollUntilVisible(
      find.byKey(const Key('biz-add-cost')),
      -200,
      scrollable: find.byType(Scrollable).last,
    );
    await Scrollable.ensureVisible(
      tester.element(find.byKey(const Key('biz-add-cost'))),
      alignment: 0.4,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('biz-add-cost')));
    await tester.pumpAndSettle();
    expect(find.text(L.costType), findsOneWidget);
  });
}
