/// Settings that belong to this device, not to the money data: language,
/// visit count and the review prompt. They are never part of a backup, and
/// demo mode can't change the data they sit next to.
library;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'strings.dart';

class DevicePrefs {
  DevicePrefs._(this._prefs);

  final SharedPreferences? _prefs;

  static const _langKey = 'ev_language';
  static const _visitsKey = 'ev_visits';
  static const _reviewKey = 'ev_review_done';
  static const _panelsKey = 'ev_collapsed_panels';

  static SharedPreferences? _shared;

  /// Wide-screen side panels the user minimized (by panel id).
  static final collapsedPanels = ValueNotifier<Set<String>>({});

  static void togglePanel(String id) {
    final next = {...collapsedPanels.value};
    if (!next.remove(id)) next.add(id);
    collapsedPanels.value = next;
    _shared?.setStringList(_panelsKey, next.toList());
  }

  /// Visits after which the review prompt appears (once, until dismissed).
  static const reviewAfterVisits = 3;

  /// App language; the app rebuilds when it changes.
  final language = ValueNotifier(AppLanguage.en);

  /// Times the app was opened on this device (this one included).
  int visits = 0;

  /// True once the review prompt was answered or dismissed.
  bool reviewDone = false;

  /// Reads the saved values and counts this visit.
  static Future<DevicePrefs> load() async {
    final prefs = await SharedPreferences.getInstance();
    final d = DevicePrefs._(prefs)
      ..visits = (prefs.getInt(_visitsKey) ?? 0) + 1
      ..reviewDone = prefs.getBool(_reviewKey) ?? false;
    d.language.value = prefs.getString(_langKey) == AppLanguage.es.name
        ? AppLanguage.es
        : AppLanguage.en;
    L.lang = d.language.value;
    _shared = prefs;
    collapsedPanels.value = {...?prefs.getStringList(_panelsKey)};
    await prefs.setInt(_visitsKey, d.visits);
    return d;
  }

  /// Not saved anywhere (tests).
  factory DevicePrefs.memory({int visits = 1}) =>
      DevicePrefs._(null)..visits = visits;

  bool get showReviewPrompt => visits > reviewAfterVisits && !reviewDone;

  void dismissReview() {
    reviewDone = true;
    _prefs?.setBool(_reviewKey, true);
  }

  void setLanguage(AppLanguage lang) {
    L.lang = lang;
    _prefs?.setString(_langKey, lang.name);
    language.value = lang;
  }
}
