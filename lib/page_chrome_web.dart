import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// Colors the page behind the app and the browser's theme color.
void setPageColor(Color color) {
  final hex =
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
  web.document.documentElement?.setAttribute('style', '--ev-bg: $hex');
  web.document
      .querySelector('meta[name=theme-color]')
      ?.setAttribute('content', hex);
}
