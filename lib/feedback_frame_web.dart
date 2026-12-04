import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// The Google Form shown inside the app with an <iframe>.
Widget feedbackFrame(String url) => HtmlElementView.fromTagName(
  key: const ValueKey('feedback-frame'),
  tagName: 'iframe',
  onElementCreated: (element) {
    final frame = element as web.HTMLIFrameElement;
    frame.src = url;
    frame.title = 'Feedback form';
    frame.style
      ..border = '0'
      ..width = '100%'
      ..height = '100%';
  },
);
