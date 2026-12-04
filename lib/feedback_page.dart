import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'feedback_frame.dart';
import 'theme.dart';

/// Short link people can share; the long one below is what gets embedded.
const feedbackShareUrl = 'https://forms.gle/nNkGkDSVuKyMyt6b8';
const _formUrl =
    'https://docs.google.com/forms/d/e/'
    '1FAIpQLSfuKJJiMd-xG2jLu9cr-klZe-W0qW6VZzBAWloMkeo_juygJQ/viewform';

/// Settings → Send feedback: the Google Form, right inside the app.
class FeedbackPage extends StatelessWidget {
  const FeedbackPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: const Text('Send feedback')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Text(
              'Ideas, problems, anything you\'d change. It takes about a '
              'minute and no account is needed.',
              style: TextStyle(
                fontSize: 15,
                height: 1.5,
                color: c.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: ColoredBox(
                  color: Colors.white,
                  child: feedbackFrame('$_formUrl?embedded=true'),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Sent to a Google Form. Only what you type is shared.',
                      style: TextStyle(fontSize: 13, color: c.muted),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => launchUrl(
                      Uri.parse(feedbackShareUrl),
                      webOnlyWindowName: '_blank',
                    ),
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: const Text('New tab'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
