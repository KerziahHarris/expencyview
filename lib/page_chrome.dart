/// Keeps the browser around the app (the strip behind the phone's status bar
/// and swipe bar) the same color as the app's background.
library;

export 'page_chrome_stub.dart'
    if (dart.library.js_interop) 'page_chrome_web.dart';
