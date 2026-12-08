// Finds and opens tabs: Personal, Business and Calculator are in the
// footer; the rest are in the menu at the top right.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _menu = find.byKey(const Key('tab-menu'));

Finder _menuItem(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is PopupMenuItem),
  matching: find.text(label),
);

/// Whether the tab called [label] is anywhere (footer or menu).
Future<bool> hasTab(WidgetTester tester, String label) async {
  if (find.byTooltip(label).evaluate().isNotEmpty) return true;
  if (_menu.evaluate().isEmpty) return false;
  await tester.tap(_menu);
  await tester.pumpAndSettle();
  final found = _menuItem(label).evaluate().isNotEmpty;
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await tester.pumpAndSettle();
  return found;
}

/// Opens the tab called [label] from the footer or the top-right menu.
Future<void> openTab(WidgetTester tester, String label) async {
  final footer = find.byTooltip(label);
  if (footer.evaluate().isNotEmpty) {
    await tester.tap(footer.first);
  } else {
    await tester.tap(_menu);
    await tester.pumpAndSettle();
    await tester.tap(_menuItem(label));
  }
  await tester.pumpAndSettle();
}
