/// Saving and opening backup files: real browser download / file picker on
/// the web, nothing elsewhere (tests).
library;

export 'backup_file_stub.dart'
    if (dart.library.js_interop) 'backup_file_web.dart';
