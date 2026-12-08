import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Downloads [text] as a file called [name].
Future<void> saveTextFile(String name, String text) async {
  final blob = web.Blob(
    [text.toJS].toJS,
    web.BlobPropertyBag(type: 'application/json'),
  );
  final url = web.URL.createObjectURL(blob);
  final link = web.HTMLAnchorElement()
    ..href = url
    ..download = name
    ..style.display = 'none';
  web.document.body?.append(link);
  link.click();
  link.remove();
  Timer(const Duration(seconds: 5), () => web.URL.revokeObjectURL(url));
}

/// Lets the user choose a backup file; returns its text (null = cancelled).
Future<String?> pickTextFile() {
  final done = Completer<String?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = '.expencyview,application/json,.json';
  input.onchange = (web.Event _) {
    final file = input.files?.item(0);
    if (file == null) {
      done.complete(null);
      return;
    }
    file.text().toDart.then(
      (t) => done.complete(t.toDart),
      onError: (Object _) => done.complete(null),
    );
  }.toJS;
  input.oncancel = (web.Event _) {
    if (!done.isCompleted) done.complete(null);
  }.toJS;
  input.click();
  return done.future;
}
