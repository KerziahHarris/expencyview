/// App-wide actions any screen can reach: demo mode on/off, language and
/// the device settings. Provided by ExpenseApp in main.dart.
library;

import 'package:flutter/widgets.dart';

import 'device_prefs.dart';
import 'strings.dart';

class AppControls extends InheritedWidget {
  const AppControls({
    super.key,
    required this.device,
    required this.inDemo,
    required this.enterDemo,
    required this.exitDemo,
    required this.setLanguage,
    required super.child,
  });

  final DevicePrefs device;

  /// True while the sample-data store is shown instead of the real one.
  final bool inDemo;

  /// Swaps in the sample-data store; the real store is saved first and is
  /// not touched until [exitDemo].
  final VoidCallback enterDemo;
  final VoidCallback exitDemo;
  final ValueChanged<AppLanguage> setLanguage;

  /// Null in widget tests that build a page without the app around it.
  static AppControls? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppControls>();

  @override
  bool updateShouldNotify(AppControls old) => inDemo != old.inDemo;
}
