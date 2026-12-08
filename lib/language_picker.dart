/// Language dropdown with flag pictures, and the "translations may be
/// wrong" note shown in Spanish.
library;

import 'package:material_ui/material_ui.dart';

import 'app_controls.dart';
import 'feedback_page.dart';
import 'strings.dart';
import 'theme.dart';

class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key});

  /// Language names are written in their own language, so they never
  /// change with the app language.
  static const _names = {
    AppLanguage.en: ('English', 'assets/flags/us.png'),
    AppLanguage.es: ('Español', 'assets/flags/mx.png'),
  };

  @override
  Widget build(BuildContext context) {
    final controls = AppControls.maybeOf(context);
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<AppLanguage>(
          key: const Key('language-picker'),
          isExpanded: true,
          initialValue: L.lang,
          decoration: InputDecoration(
            labelText: L.language,
            prefixIcon: const Icon(Icons.translate_rounded),
            border: const OutlineInputBorder(),
          ),
          items: [
            for (final MapEntry(key: lang, value: (name, flag))
                in _names.entries)
              DropdownMenuItem(
                value: lang,
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: Image.asset(
                        flag,
                        height: 20,
                        excludeFromSemantics: true,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: c.text),
                      ),
                    ),
                  ],
                ),
              ),
          ],
          onChanged: (lang) {
            if (lang != null && lang != L.lang) controls?.setLanguage(lang);
          },
        ),
        if (L.isSpanish) const TranslationNote(),
      ],
    );
  }
}

/// "Translations may be wrong" with a link to report a mistake.
class TranslationNote extends StatelessWidget {
  const TranslationNote({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      // Wraps so the link drops below the note on narrow screens.
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Icon(Icons.info_outline, size: 18, color: c.textSecondary),
          const SizedBox(width: 6),
          Text(
            L.translationNote,
            style: TextStyle(fontSize: 14, color: c.textSecondary),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const FeedbackPage()),
            ),
            child: Text(L.reportTranslation),
          ),
        ],
      ),
    );
  }
}
