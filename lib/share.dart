/// Sharing the app link: the phone's share sheet where the browser has one,
/// otherwise the link is copied.
library;

export 'share_stub.dart' if (dart.library.js_interop) 'share_web.dart';

/// Public address of the app.
const appUrl = 'https://kerziahharris.github.io/expencyview/';

/// Tip jar. Empty = the link is hidden; put the Ko-fi page address here.
const kofiUrl = '';
