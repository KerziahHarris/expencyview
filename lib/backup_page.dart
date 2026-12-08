import 'package:material_ui/material_ui.dart';

import 'backup.dart';
import 'backup_file.dart';
import 'store.dart';
import 'theme.dart';
import 'strings.dart';

/// Settings → Back up & restore: encrypted export and import.
class BackupPage extends StatefulWidget {
  const BackupPage({super.key, required this.store, this.pickFile});

  final ExpenseStore store;

  /// File picker (tests pass their own).
  final Future<String?> Function()? pickFile;

  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  final _importPass = TextEditingController();
  bool _understood = false;
  bool _busy = false;
  String? _message;
  bool _messageIsError = false;

  @override
  void dispose() {
    _pass.dispose();
    _confirm.dispose();
    _importPass.dispose();
    super.dispose();
  }

  /// Shows [text] at the top of the page and in a snack bar, so it's seen
  /// wherever the page is scrolled.
  void _say(String text, {bool error = false}) {
    if (!mounted) return;
    setState(() {
      _message = text;
      _messageIsError = error;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  String? get _exportProblem {
    if (_pass.text.length < minPassphraseLength) {
      return L.atLeastChars(minPassphraseLength);
    }
    if (_confirm.text != _pass.text) return L.passphrasesDontMatch;
    if (!_understood) return L.tickToConfirm;
    return null;
  }

  Future<void> _export() async {
    setState(() => _busy = true);
    try {
      final text = await exportEncrypted(widget.store, _pass.text);
      final day = DateTime.now().toIso8601String().substring(0, 10);
      await saveTextFile('expencyview-$day.expencyview', text);
      _pass.clear();
      _confirm.clear();
      _say(L.backupSaved);
    } on BackupException catch (e) {
      _say(e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final text = await (widget.pickFile ?? pickTextFile)();
    if (text == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final preview = await readEncrypted(text, _importPass.text);
      if (!mounted) return;
      setState(() => _busy = false); // no spinner behind the dialog
      final ok = await _confirmReplace(preview);
      if (ok != true) return;
      await widget.store.restoreBackup(preview.data);
      _importPass.clear();
      _say(L.backupRestored);
    } on BackupException catch (e) {
      _say(e.message, error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool?> _confirmReplace(BackupPreview p) => showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(L.replaceDataQ),
      content: Text(
        '${L.backupSummary(p.folderCount, p.itemCount)}'
        '${p.hasBusiness ? L.backupPlusBusiness : ''}'
        '${p.exportedAt == null ? '' : L.backupSavedOn(shortDate(p.exportedAt!.toLocal()))}.'
        '${L.backupReplaceWarning}',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(L.cancel),
        ),
        FilledButton(
          key: const Key('confirm-restore'),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(L.replace),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final demo = widget.store.isDemo;
    Widget section(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: c.section,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
              const SizedBox(height: 10),
              ...children,
            ],
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(L.backupTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(L.backupIntro, style: TextStyle(color: c.textSecondary)),
          const SizedBox(height: 16),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                _message!,
                key: const Key('backup-message'),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _messageIsError ? c.negative : c.savingsGreen,
                ),
              ),
            ),
          section(L.saveBackup, [
            TextField(
              key: const Key('export-pass'),
              controller: _pass,
              obscureText: true,
              enabled: !demo,
              decoration: InputDecoration(
                labelText: L.passphraseLabel,
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('export-confirm'),
              controller: _confirm,
              obscureText: true,
              enabled: !demo,
              decoration: InputDecoration(
                labelText: L.typeItAgain,
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: c.expenseBlue.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(L.passphraseWarning, style: TextStyle(color: c.text)),
            ),
            CheckboxListTile(
              key: const Key('export-understood'),
              contentPadding: EdgeInsets.zero,
              value: _understood,
              onChanged: demo
                  ? null
                  : (v) => setState(() => _understood = v ?? false),
              title: Text(L.passphraseUnderstood),
            ),
            FilledButton.icon(
              key: const Key('export-button'),
              onPressed: demo || _busy || _exportProblem != null
                  ? null
                  : _export,
              icon: const Icon(Icons.download_rounded),
              label: Text(demo ? L.notWithSample : L.saveBackupFile),
            ),
            if (!demo && _exportProblem != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _exportProblem!,
                  style: TextStyle(fontSize: 13, color: c.muted),
                ),
              ),
          ]),
          section(L.restoreBackup, [
            Text(L.restoreIntro, style: TextStyle(color: c.textSecondary)),
            const SizedBox(height: 12),
            TextField(
              key: const Key('import-pass'),
              controller: _importPass,
              obscureText: true,
              enabled: !demo,
              decoration: InputDecoration(
                labelText: L.backupPassphrase,
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('import-button'),
              onPressed: demo || _busy || _importPass.text.isEmpty
                  ? null
                  : _import,
              icon: const Icon(Icons.upload_file_rounded),
              label: Text(L.chooseBackupFile),
            ),
          ]),
          if (_busy) const Center(child: CircularProgressIndicator()),
        ],
      ),
    );
  }
}
