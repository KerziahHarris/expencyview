import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:expensive/backup_page.dart';
import 'package:expensive/theme.dart';

import 'package:expensive/backup.dart';
import 'package:expensive/business.dart';
import 'package:expensive/store.dart';

// Fewer PBKDF2 rounds keep tests fast; the app uses [defaultIterations].
const _it = 2000;
const _pass = 'correct horse';

ExpenseStore _sample() => ExpenseStore.memory()
  ..loadForTest({'payAmount': 4200, 'payFrequency': 'monthly'})
  ..setMode(AppMode.both)
  ..business = BusinessData.sample();

void main() {
  test('round trip restores everything', () async {
    final file = await exportEncrypted(_sample(), _pass, iterations: _it);
    final preview = await readEncrypted(file, _pass);
    expect(preview.hasBusiness, isTrue);

    final target = ExpenseStore.memory();
    await target.restoreBackup(preview.data);
    expect(target.payAmount, 4200);
    expect(target.mode, AppMode.both);
    expect(target.business.name, 'Sample Bakery');
  });

  test('file never contains the passphrase or plain data', () async {
    final file = await exportEncrypted(_sample(), _pass, iterations: _it);
    expect(file, isNot(contains(_pass)));
    expect(file, isNot(contains('Bakery')));
    expect(file, isNot(contains('4200')));
    final again = await exportEncrypted(_sample(), _pass, iterations: _it);
    final a = jsonDecode(file), b = jsonDecode(again);
    expect(a['salt'], isNot(b['salt'])); // random salt
    expect(a['iv'], isNot(b['iv'])); // random IV
  });

  test('wrong passphrase is refused', () async {
    final file = await exportEncrypted(_sample(), _pass, iterations: _it);
    expect(
      () => readEncrypted(file, 'wrong passphrase'),
      throwsA(
        isA<BackupException>().having(
          (e) => e.problem,
          'problem',
          BackupProblem.wrongPassphrase,
        ),
      ),
    );
  });

  test('corrupt or foreign files are refused', () async {
    final file = await exportEncrypted(_sample(), _pass, iterations: _it);
    final j = jsonDecode(file) as Map<String, dynamic>;
    final bytes = base64Decode(j['data'] as String);
    bytes[5] ^= 0xFF; // flip a byte of ciphertext
    final tampered = jsonEncode({...j, 'data': base64Encode(bytes)});

    Matcher problem(BackupProblem p) =>
        throwsA(isA<BackupException>().having((e) => e.problem, 'problem', p));
    expect(
      () => readEncrypted(tampered, _pass),
      problem(BackupProblem.wrongPassphrase),
    );
    expect(
      () => readEncrypted('hello', _pass),
      problem(BackupProblem.notBackup),
    );
    expect(
      () => readEncrypted('{"format":"other"}', _pass),
      problem(BackupProblem.notBackup),
    );
    expect(
      () => readEncrypted(jsonEncode({...j, 'salt': '!!'}), _pass),
      problem(BackupProblem.corrupt),
    );
    expect(
      () => readEncrypted(jsonEncode({...j, 'iterations': 1}), _pass),
      problem(BackupProblem.corrupt),
    );
    expect(
      () => readEncrypted(jsonEncode({...j, 'v': 9}), _pass),
      problem(BackupProblem.newerApp),
    );
  });

  test('short passphrase is refused', () async {
    expect(
      () => exportEncrypted(_sample(), 'short', iterations: _it),
      throwsA(isA<BackupException>()),
    );
  });

  test('failed import leaves current data alone', () async {
    final target = ExpenseStore.memory()..setPayAmount(100);
    final file = await exportEncrypted(_sample(), _pass, iterations: _it);
    try {
      final p = await readEncrypted(file, 'nope nope nope');
      await target.restoreBackup(p.data);
    } on BackupException {
      // expected
    }
    expect(target.payAmount, 100);
  });

  test('default iterations are at least OWASP minimum', () {
    expect(defaultIterations, greaterThanOrEqualTo(600000));
  });

  Future<void> settle(WidgetTester tester) async {
    // Real crypto runs outside the fake clock: let it finish, then draw.
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Future<void> openPage(WidgetTester tester, ExpenseStore store, String file) =>
      tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(Brightness.light),
          home: BackupPage(store: store, pickFile: () async => file),
        ),
      );

  testWidgets('UI: restore asks first, then replaces', (tester) async {
    final file = await tester.runAsync(
      () => exportEncrypted(_sample(), _pass, iterations: _it),
    );
    final store = ExpenseStore.memory()..setPayAmount(100);
    await openPage(tester, store, file!);
    await tester.enterText(find.byKey(const Key('import-pass')), _pass);
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('import-button')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('import-button')));
    await settle(tester);
    expect(find.text('Replace your data?'), findsOneWidget);
    expect(store.payAmount, 100); // nothing changed yet
    await tester.tap(find.byKey(const Key('confirm-restore')));
    await settle(tester);
    expect(store.payAmount, 4200);
    expect(find.text('Backup restored.'), findsOneWidget);
  });

  testWidgets('UI: wrong passphrase shows a message, keeps data', (
    tester,
  ) async {
    final file = await tester.runAsync(
      () => exportEncrypted(_sample(), _pass, iterations: _it),
    );
    final store = ExpenseStore.memory()..setPayAmount(100);
    await openPage(tester, store, file!);
    await tester.enterText(find.byKey(const Key('import-pass')), 'wrong one');
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('import-button')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('import-button')));
    await settle(tester);
    expect(find.textContaining('Wrong passphrase'), findsOneWidget);
    expect(store.payAmount, 100);
  });

  testWidgets('UI: export needs 8+ chars, a match and the warning ticked', (
    tester,
  ) async {
    await openPage(tester, ExpenseStore.memory(), '');
    FilledButton button() =>
        tester.widget(find.byKey(const Key('export-button')));
    await tester.enterText(find.byKey(const Key('export-pass')), 'short');
    await tester.pump();
    expect(button().onPressed, isNull);
    await tester.enterText(find.byKey(const Key('export-pass')), _pass);
    await tester.enterText(find.byKey(const Key('export-confirm')), _pass);
    await tester.pump();
    expect(button().onPressed, isNull); // warning not ticked
    await tester.tap(find.byKey(const Key('export-understood')));
    await tester.pump();
    expect(button().onPressed, isNotNull);
  });
}
