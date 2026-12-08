import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Opens the browser's share sheet. False when there is none or it failed,
/// so the caller can copy the link instead. Closing the sheet counts as done.
Future<bool> shareLink(String title, String text, String url) async {
  final data = web.ShareData(title: title, text: text, url: url);
  final nav = web.window.navigator;
  try {
    if (!nav.canShare(data)) return false;
    await nav.share(data).toDart;
    return true;
  } catch (e) {
    // AbortError = the user closed the sheet; anything else: copy instead.
    return e.toString().contains('AbortError');
  }
}
