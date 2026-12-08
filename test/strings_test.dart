import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:expensive/strings.dart';
import 'package:expensive/strings_es.dart';

void main() {
  // English text of every key, read from strings.dart itself.
  final src = File('lib/strings.dart').readAsStringSync();
  final english = {
    for (final m in RegExp(
      r"_[tf]\(\s*'(\w+)',\s*'((?:[^'\\]|\\.)*)'",
    ).allMatches(src))
      m.group(1)!: m.group(2)!,
  };
  Set<String> holes(String s) =>
      RegExp(r'\{(\w+)\}').allMatches(s).map((m) => m.group(1)!).toSet();

  test('every Spanish key exists in English', () {
    expect(english, isNotEmpty);
    for (final key in esStrings.keys) {
      expect(english.containsKey(key), isTrue, reason: key);
    }
  });

  test('Spanish keeps the same {placeholders}', () {
    for (final MapEntry(:key, :value) in esStrings.entries) {
      expect(holes(value), holes(english[key]!), reason: key);
    }
  });

  test('language switch picks Spanish, falls back to English', () {
    addTearDown(() => L.lang = AppLanguage.en);
    L.lang = AppLanguage.es;
    expect(L.welcomeTitle, 'Te damos la bienvenida a ExpencyView');
    expect(L.removesIn(3, '21 dic 2026'), 'Se elimina en 3 días · 21 dic 2026');
    L.lang = AppLanguage.en;
    expect(L.welcomeTitle, 'Welcome to ExpencyView');
  });
}
