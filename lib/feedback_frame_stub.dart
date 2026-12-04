import 'package:material_ui/material_ui.dart';

/// Outside the browser there's no <iframe>; the page shows its
/// "open in a new tab" button instead.
Widget feedbackFrame(String url) =>
    const SizedBox.shrink(key: ValueKey('feedback-frame'));
