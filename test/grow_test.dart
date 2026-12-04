import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:expensive/main.dart';
import 'package:expensive/store.dart';

void phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1179, 2556);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> reveal(WidgetTester tester, Finder f) async {
  await tester.dragUntilVisible(
    f,
    find.byType(Scrollable).last,
    const Offset(0, -250),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Swipe between tabs; Learn and Calculator always there', (
    tester,
  ) async {
    phone(tester);
    final store = ExpenseStore.memory();
    await tester.pumpWidget(ExpenseApp(store: store));
    expect(find.byTooltip('Learn'), findsOneWidget);
    expect(find.byTooltip('Calculator'), findsOneWidget);
    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(
      find.text('Type in real numbers and see what changes.'),
      findsOneWidget,
    );
  });

  testWidgets('Learn: try your numbers updates live', (tester) async {
    phone(tester);
    final store = ExpenseStore.memory();
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.tap(find.byTooltip('Learn'));
    await tester.pumpAndSettle();
    expect(find.textContaining('For learning only'), findsOneWidget);
    await reveal(tester, find.byKey(const ValueKey('cc-try')));
    await tester.tap(find.text('Try your numbers').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('cc-payment')), '100');
    await tester.pumpAndSettle();
    expect(find.textContaining('never pays it off'), findsOneWidget);
  });

  testWidgets('Calculator: growth, loan cost, word lookup', (tester) async {
    phone(tester);
    final store = ExpenseStore.memory();
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.tap(find.byTooltip('Calculator'));
    await tester.pumpAndSettle();
    // Loan cost is the first tool.
    expect(find.byKey(const ValueKey('loan-amount')), findsOneWidget);

    await tester.tap(find.text('Grow savings'));
    await tester.pump(const Duration(milliseconds: 300));
    // Default: $100 a month at 4.2% for 20 years.
    await tester.dragUntilVisible(
      find.byKey(const ValueKey('grow-result')),
      find.byType(Scrollable).last,
      const Offset(0, -250),
    );
    expect(find.text('In 20 years: \$37,513'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).last, const Offset(0, 3000));
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Word lookup'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byKey(const ValueKey('word-search')), 'teaser');
    await tester.pumpAndSettle();
    expect(find.textContaining('only lasts a few months'), findsOneWidget);
  });

  testWidgets('Learn is a guided path: one lesson at a time', (tester) async {
    phone(tester);
    final store = ExpenseStore.memory();
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.tap(find.byTooltip('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 · Plug the leaks'), findsOneWidget);
    expect(find.byKey(const Key('learn-back')), findsNothing);
    await reveal(tester, find.byKey(const Key('learn-next')));
    await tester.tap(find.byKey(const Key('learn-next')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Lesson 2 of 4'), findsOneWidget);
    // Jump to step 3 on the path.
    await tester.drag(find.byType(Scrollable).last, const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tester.tap(find.text("3. Grow what's left"));
    await tester.pumpAndSettle();
    expect(find.text("Step 3 · Grow what's left"), findsWidgets);
  });

  testWidgets('Update pop-up offers the Learn tour after the budget tour', (
    tester,
  ) async {
    phone(tester);
    final store = ExpenseStore.memory()
      ..loadForTest({
        'payAmount': 3000,
        'payFrequency': 'monthly',
        'folders': [
          {'id': 'b1', 'name': 'Housing', 'type': 'budget', 'files': []},
        ],
      });
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('Try the new guided tour'), findsNothing);
    await tester.tap(find.text('Take the Learn tour'));
    await tester.pumpAndSettle();
    expect(find.text('Learn: a guided path'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(const Key('learn-tour-next')));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('learn-tour-next')), findsNothing);
    expect(store.needsUpdateNotice, isFalse);
  });

  testWidgets('Wide screens: side panels, Chart leaves the footer', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(2880, 1800);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final store = ExpenseStore.memory()
      ..loadForTest({'payAmount': 3000, 'payFrequency': 'monthly'})
      ..markWelcomeSeen();
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('At a glance'), findsOneWidget);
    expect(find.text('Where your money goes'), findsOneWidget);
    expect(find.byTooltip('Chart'), findsNothing);
    await tester.tap(find.byKey(const Key('wide-open-learn')));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 · Plug the leaks'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('Learn place is saved', (tester) async {
    final store = ExpenseStore.memory()..setLearnPlace(1, 2);
    final again = ExpenseStore.memory()..loadForTest(store.toJsonForTest());
    expect((again.learnStep, again.learnLesson), (1, 2));
    expect(again.learnSeen, contains('1-2'));
  });

  testWidgets('Send feedback opens inside the app', (tester) async {
    phone(tester);
    final store = ExpenseStore.memory();
    await tester.pumpWidget(ExpenseApp(store: store));
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await reveal(tester, find.text('Send feedback'));
    await tester.tap(find.text('Send feedback'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('feedback-frame')), findsOneWidget);
  });
}
