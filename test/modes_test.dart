import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensive/business.dart';
import 'package:expensive/business_calendar.dart' show monthPromptShown;
import 'package:expensive/device_prefs.dart';
import 'package:expensive/main.dart';
import 'package:expensive/store.dart';
import 'package:expensive/strings.dart';
import 'package:expensive/theme.dart';

import 'tabs.dart';

void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1179, 2556);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void wide(WidgetTester tester) {
  tester.view.physicalSize = const Size(2880, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Tooltips name the footer buttons.
Finder tab(String label) => find.byTooltip(label);


void main() {
  setUp(() => AppShell.firstRunPointers = false);
  tearDown(() => L.lang = AppLanguage.en);

  testWidgets('Business mode: business is home, Compare replaces Budget', (
    tester,
  ) async {
    phone(tester);
    final store = ExpenseStore.memory()
      ..payAmount = 3000
      ..showRecommended = true
      ..setMode(AppMode.business);
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Your business'), findsOneWidget);
    expect(await hasTab(tester, 'Compare'), isTrue);
    expect(await hasTab(tester, 'Budget'), isFalse);
    expect(await hasTab(tester, 'Chart'), isFalse);

    // Add other money in through the editor.
    await tester.scrollUntilVisible(
      find.byKey(const Key('biz-add-revenue')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(const Key('biz-add-revenue')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('biz-line-name')), 'Sales');
    await tester.enterText(find.byKey(const Key('biz-line-amount')), '4,000');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(store.business.monthlyRevenue, 4000);
    expect(find.textContaining('\$4,000'), findsWidgets);

    // Compare tab: add an option.
    await openTab(tester, 'Compare');
    await tester.tap(find.byKey(const Key('compare-add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('option-name')), 'Flyers');
    await tester.enterText(find.byKey(const Key('option-cost')), '50');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(store.business.options.single.name, 'Flyers');
    expect(find.text('Flyers'), findsOneWidget);
  });

  testWidgets('Both mode: personal home plus Business and Compare tabs', (
    tester,
  ) async {
    phone(tester);
    final store = ExpenseStore.memory()
      ..payAmount = 3000
      ..setMode(AppMode.both)
      ..business = BusinessData.sample();
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.pumpAndSettle();
    expect(await hasTab(tester, 'Business'), isTrue);
    // Compare gets its own tab next to Business.
    expect(await hasTab(tester, 'Compare'), isTrue);
    expect(await hasTab(tester, 'Chart'), isTrue);
    await tester.tap(tab('Business'));
    await tester.pumpAndSettle();
    expect(find.text('Sample Bakery'), findsOneWidget);
  });

  testWidgets('Personal mode hides business', (tester) async {
    phone(tester);
    final store = ExpenseStore.memory()..payAmount = 3000;
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.pumpAndSettle();
    expect(await hasTab(tester, 'Business'), isFalse);
    expect(await hasTab(tester, 'Compare'), isFalse);
  });

  testWidgets('Business choice on welcome opens the business setup', (
    tester,
  ) async {
    phone(tester);
    final store = ExpenseStore.memory()..seenWelcome = false;
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('mode-business')));
    await tester.tap(find.byKey(const Key('mode-business')));
    await tester.pumpAndSettle();
    expect(store.mode, AppMode.business);
    expect(find.text('Business setup'), findsOneWidget);
    // Business only: "Make it comfortable" first, then the business.
    await tester.tap(find.byKey(const Key('tour-next')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('biz-tour-name')), 'Shop');
    await tester.tap(find.byKey(const Key('biz-type-services')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tour-next')));
    await tester.pumpAndSettle();
    expect(store.business.name, 'Shop');
    expect(store.business.type, BizType.services);
    // Next: how they get paid. Per job skips the customers step.
    await tester.tap(find.byKey(const Key('biz-style-jobs')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tour-next')));
    await tester.pumpAndSettle();
    expect(store.business.style, BizStyle.jobs);
    // What you sell: per-job rows have only a name and a price.
    await tester.tap(find.byKey(const Key('biz-tour-add-price')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('prod-0-cost')), findsNothing);
    await tester.enterText(find.byKey(const Key('prod-0-name')), 'XL tattoo');
    await tester.enterText(find.byKey(const Key('prod-0-price')), '200');
    await tester.tap(find.byKey(const Key('tour-next')));
    await tester.pumpAndSettle();
    expect(store.business.products.single.currentPrice, 200);
    // Money out, asked like the budget tour: rent is in "Your space".
    expect(find.text(L.bizStepSpaceTitle), findsWidgets);
    expect(find.text(L.bizFixedRent), findsOneWidget);
  });

  testWidgets('Back to the 3 choices from the first tour step', (
    tester,
  ) async {
    phone(tester);
    final store = ExpenseStore.memory()..seenWelcome = false;
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('mode-both')));
    await tester.tap(find.byKey(const Key('mode-both')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tour-change-choice')));
    await tester.pumpAndSettle();
    expect(store.seenWelcome, isFalse);
    expect(find.byKey(const Key('mode-business')), findsOneWidget);
    // Choose again: straight into the business tour this time.
    await tester.ensureVisible(find.byKey(const Key('mode-business')));
    await tester.tap(find.byKey(const Key('mode-business')));
    await tester.pumpAndSettle();
    expect(store.mode, AppMode.business);
    expect(find.text('Business setup'), findsOneWidget);
    // First time, X also goes back to the choices (no "leave" question).
    await tester.tap(find.byKey(const Key('tour-exit')));
    await tester.pumpAndSettle();
    expect(find.text(L.leaveTourQ), findsNothing);
    expect(store.seenWelcome, isFalse);
    expect(find.byKey(const Key('mode-business')), findsOneWidget);
  });

  testWidgets('Business page: personal-style cards and cost groups', (
    tester,
  ) async {
    phone(tester);
    final store = ExpenseStore.memory()
      ..setMode(AppMode.business)
      ..business = BusinessData.sample();
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.pumpAndSettle();
    final b = store.business;
    expect(find.byKey(const Key('biz-profit')), findsOneWidget);
    expect(find.text(money(b.profit.abs())), findsWidgets);
    final fixed = '${L.fixedCosts} · ${money(b.fixedCosts)}';
    await tester.scrollUntilVisible(
      find.text(fixed),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    final rent = b.costs.firstWhere((l) => l.kind == CostKind.fixed).label;
    expect(find.text(rent), findsOneWidget);
    // Groups fold like personal folders.
    await tester.tap(find.text(fixed));
    await tester.pumpAndSettle();
    expect(find.text(rent), findsNothing);
  });

  testWidgets('Update pop-up offers "Add a business" to personal users', (
    tester,
  ) async {
    phone(tester);
    final store = ExpenseStore.memory()
      ..loadForTest({'payAmount': 3000, 'seenVersion': '1.4'});
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text(L.updateBusiness), findsOneWidget);
    await tester.tap(find.byKey(const Key('update-add-business')));
    await tester.pumpAndSettle();
    expect(store.mode, AppMode.both);
    expect(find.text('Business setup'), findsOneWidget);
    // No "back to the 3 choices" outside the welcome.
    expect(find.byKey(const Key('tour-change-choice')), findsNothing);
  });

  testWidgets('Wide screen: side panels minimize and remember it', (
    tester,
  ) async {
    wide(tester);
    DevicePrefs.collapsedPanels.value = {};
    final store = ExpenseStore.memory()..payAmount = 3000;
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.pumpAndSettle();
    final toggle = find.byKey(const Key('panel-toggle-glance'));
    expect(toggle, findsOneWidget);
    expect(find.byTooltip(L.minimize), findsWidgets);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(DevicePrefs.collapsedPanels.value, contains('glance'));
    expect(find.byTooltip(L.expand), findsOneWidget);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(DevicePrefs.collapsedPanels.value, isEmpty);
  });

  testWidgets('Demo: sample data, header, pointers, exit leaves real data', (
    tester,
  ) async {
    phone(tester);
    SharedPreferences.setMockInitialValues({});
    final store = ExpenseStore.memory()
      ..payAmount = 1234
      ..seenWelcome = false;
    final before = store.toJsonForTest().toString();
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('welcome-demo')));
    await tester.tap(find.byKey(const Key('welcome-demo')));
    await tester.pumpAndSettle();
    expect(find.text('Try ExpencyView with sample data'), findsOneWidget);
    await tester.tap(find.byKey(const Key('demo-start')));
    // The pointer arrow bounces until closed, so pump in steps.
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }

    // Permanent header and the first pointer.
    expect(
      find.textContaining('Demo Mode', findRichText: true),
      findsOneWidget,
    );
    expect(find.byKey(const Key('coach-next')), findsOneWidget);
    var steps = 0;
    while (find.byKey(const Key('coach-next')).evaluate().isNotEmpty &&
        steps < 10) {
      await tester.tap(find.byKey(const Key('coach-next')));
      // Next step, or the fade-out after the last one.
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      steps++;
    }
    expect(steps, 6); // totals, tabs, business, menu, settings, exit
    await tester.pumpAndSettle();
    expect(find.text('\$3,200'), findsWidgets);

    // Edit something in the demo, then leave.
    await tester.tap(find.text('Exit demo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Demo Mode', findRichText: true), findsNothing);
    expect(store.toJsonForTest().toString(), before);
    expect(store.payAmount, 1234);
    // Nothing was written to storage by the demo.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), isEmpty);
    // The real store hasn't seen the welcome yet, so it shows again.
    expect(find.text('Welcome to ExpencyView'), findsOneWidget);
  });

  testWidgets('Spanish hides Learn and shows the translation note', (
    tester,
  ) async {
    phone(tester);
    final store = ExpenseStore.memory()..seenWelcome = false;
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('Translations may be wrong.'), findsNothing);

    await tester.tap(find.byKey(const Key('language-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Español').last);
    await tester.pumpAndSettle();
    expect(L.lang, AppLanguage.es);
    expect(find.text('Te damos la bienvenida a ExpencyView'), findsOneWidget);
    // Falls back to English text until translations are added.
    expect(find.text(L.translationNote), findsOneWidget);

    await tester.ensureVisible(find.text(L.skipForNow));
    await tester.tap(find.text(L.skipForNow));
    await tester.pumpAndSettle();
    expect(await hasTab(tester, L.tabLearn), isFalse);
    expect(await hasTab(tester, L.tabCalculator), isTrue);
  });

  testWidgets('Review prompt after 3 visits; dismissing turns it off', (
    tester,
  ) async {
    phone(tester);
    final device = DevicePrefs.memory(visits: 4);
    final store = ExpenseStore.memory();
    await tester.pumpWidget(ExpenseApp(store: store, device: device));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('review-prompt')), findsOneWidget);
    await tester.tap(find.text('No thanks'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('review-prompt')), findsNothing);
    expect(device.reviewDone, isTrue);
    expect(device.showReviewPrompt, isFalse);
  });

  testWidgets('No review prompt on early visits', (tester) async {
    phone(tester);
    final store = ExpenseStore.memory();
    await tester.pumpWidget(
      ExpenseApp(store: store, device: DevicePrefs.memory(visits: 3)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('review-prompt')), findsNothing);
  });

  testWidgets('Share copies the link when there is no share sheet', (
    tester,
  ) async {
    phone(tester);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    final store = ExpenseStore.memory();
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('share-app')));
    await tester.pumpAndSettle();
    expect(copied, contains('expencyview'));
    expect(find.text('Link copied'), findsOneWidget);
  });

  testWidgets('Wide screen: At a glance follows the mode', (tester) async {
    wide(tester);
    final store = ExpenseStore.memory()
      ..payAmount = 3000
      ..setMode(AppMode.business)
      ..business = BusinessData.sample();
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.pumpAndSettle();
    // Business only: business glance, no personal "income used" line.
    expect(find.text('At a glance'), findsOneWidget);
    expect(find.textContaining('Cost-to-revenue ratio:'), findsOneWidget);
    expect(find.textContaining('of your income'), findsNothing);

    store.setMode(AppMode.personal);
    await tester.pumpAndSettle();
    expect(find.textContaining('Cost-to-revenue ratio:'), findsNothing);

    store.setMode(AppMode.both);
    await tester.pumpAndSettle();
    expect(find.textContaining('Cost-to-revenue ratio:'), findsOneWidget);
    expect(find.text('At a glance'), findsOneWidget);
  });

  test('Jobs: revenue by period, logged months win, months to log', () {
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month, 10);
    final lastMonth = DateTime(now.year, now.month - 1, 5);
    final b = BusinessData(style: BizStyle.jobs)
      ..jobs.addAll([
        Job(date: thisMonth, label: 'XL', price: 200),
        Job(date: thisMonth, label: 'S', price: 80, qty: 2),
        Job(date: lastMonth, label: 'XL', price: 200),
      ])
      ..costs.add(BizLine(label: 'Rent', amount: 100));
    expect(b.revenueFor(Period.month, now), 360);
    expect(b.profitFor(Period.month, now), 260);
    expect(b.monthsToLog(now), [DateTime(lastMonth.year, lastMonth.month)]);
    b.logMonth(lastMonth, amount: 150);
    expect(b.monthsToLog(now), isEmpty);
    expect(b.jobMonthRevenue(lastMonth), 150);
    expect(b.logged.single.jobs, 1);
    // Saved and loaded back.
    final again = BusinessData.fromJson(b.toJson());
    expect(again.style, BizStyle.jobs);
    expect(again.jobs.length, 3);
    expect(again.logged.single.amount, 150);
  });

  test('Products: money in and costs come from each product', () {
    final b = BusinessData()
      ..products.add(
        Product(
          name: 'Bread',
          prices: [PricePoint(DateTime(2026), 5)],
          unitCost: 2,
          perMonth: 100,
        ),
      );
    expect(b.monthlyRevenue, 500);
    expect(b.monthlyCosts, 200);
    expect(b.variableCosts, 200);
  });

  testWidgets('Jobs calendar: tap a day, pick a product, see it counted', (
    tester,
  ) async {
    phone(tester);
    final store = ExpenseStore.memory()
      ..setMode(AppMode.business)
      ..business = (BusinessData(style: BizStyle.jobs)
        ..products.add(
          Product(name: 'XL tattoo', prices: [PricePoint(DateTime(2026), 200)]),
        ));
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('biz-calendar')), findsOneWidget);
    final day = DateTime.now().day;
    await tester.scrollUntilVisible(
      find.byKey(Key('cal-day-$day')),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(Key('cal-day-$day')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pick-XL tattoo')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pick-XL tattoo')));
    await tester.pumpAndSettle();
    expect(store.business.jobs.single.qty, 2);
    await tester.tap(find.byKey(const Key('day-done')));
    await tester.pumpAndSettle();
    expect(store.business.monthlyRevenue, 400);
    expect(find.text('\$400'), findsWidgets);
    // Tap the month name to jump to another month and year.
    await tester.scrollUntilVisible(
      find.byKey(const Key('cal-title')),
      -150,
      scrollable: find.byType(Scrollable).last,
    );
    await Scrollable.ensureVisible(
      tester.element(find.byKey(const Key('cal-title'))),
      alignment: 0.4,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cal-title')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(L.next).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pick-month-3')));
    await tester.pumpAndSettle();
    expect(find.text(monthYear(DateTime(DateTime.now().year + 1, 3))), findsOneWidget);
  });

  testWidgets('A finished month pops up to be logged as money in', (
    tester,
  ) async {
    phone(tester);
    monthPromptShown = false;
    final now = DateTime.now();
    final store = ExpenseStore.memory()
      ..setMode(AppMode.business)
      ..business = (BusinessData(style: BizStyle.jobs)
        ..jobs.add(
          Job(
            date: DateTime(now.year, now.month - 1, 3),
            label: 'XL',
            price: 200,
          ),
        ));
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('log-it')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('log-amount')), '180');
    await tester.tap(find.byKey(const Key('log-it')));
    await tester.pumpAndSettle();
    expect(store.business.logged.single.amount, 180);
    await tester.scrollUntilVisible(
      find.byKey(const Key('biz-past')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('\$180'), findsWidgets);
  });

  testWidgets('Compare: one container per thing being compared', (
    tester,
  ) async {
    phone(tester);
    final store = ExpenseStore.memory()
      ..setMode(AppMode.business)
      ..business = BusinessData.sample();
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.pumpAndSettle();
    await openTab(tester, 'Compare');
    expect(find.byKey(Key('compare-topic-${L.demoTopicFlour}')), findsOneWidget);
  });

  testWidgets('First-time users get the demo pointers, without "exit demo"', (
    tester,
  ) async {
    phone(tester);
    AppShell.firstRunPointers = true;
    final store = ExpenseStore.memory()..seenWelcome = false;
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('mode-personal')));
    await tester.tap(find.byKey(const Key('mode-personal')));
    await tester.pumpAndSettle();
    // Finish the setup tour: the pointers wait until it has closed.
    expect(find.text(L.demoPointTotals), findsNothing);
    for (var i = 0; i < 12; i++) {
      final next = find.byKey(const Key('tour-next'));
      if (next.evaluate().isEmpty) break;
      await tester.ensureVisible(next);
      await tester.pump(const Duration(milliseconds: 400));
      if (next.evaluate().isEmpty) break;
      await tester.tap(next);
      // Timed pumps: once the tour closes the pointers bounce forever.
      for (var j = 0; j < 6; j++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text(L.demoPointTotals), findsOneWidget);
    // Step through: the top-right menu gets a pointer; no "exit demo".
    var sawMenu = false;
    for (var i = 0; i < 6; i++) {
      expect(find.text(L.demoPointExit), findsNothing);
      if (find.text(L.demoPointMenu).evaluate().isNotEmpty) sawMenu = true;
      final next = find.byKey(const Key('coach-next'));
      if (next.evaluate().isEmpty) break;
      await tester.tap(next);
      for (var j = 0; j < 5; j++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }
    expect(sawMenu, isTrue);
  });
}
