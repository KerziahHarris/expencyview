/// The embedded form: a real <iframe> on the web, a plain fallback elsewhere
/// (e.g. tests).
library;

export 'feedback_frame_stub.dart'
    if (dart.library.js_interop) 'feedback_frame_web.dart';
