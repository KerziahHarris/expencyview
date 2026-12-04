import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'accessibility.dart';
import 'budget_page.dart';
import 'feedback_page.dart';
import 'models.dart';
import 'store.dart';
import 'theme.dart';
import 'tour.dart';
import 'welcome.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.store});

  final ExpenseStore store;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final TextEditingController _pay;

  @override
  void initState() {
    super.initState();
    final amount = widget.store.payAmount;
    _pay = TextEditingController(
      text: amount == null ? '' : amount.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _pay.dispose();
    super.dispose();
  }

  void _savePay(String text) {
    final v = double.tryParse(text.replaceAll(RegExp(r'[,\$ ]'), ''));
    widget.store.setPayAmount(v);
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Set up your money first, then choose what you see.',
              style: TextStyle(color: context.colors.textSecondary),
            ),
            const SizedBox(height: 16),
            _Group(
              icon: Icons.payments_outlined,
              title: '1. Your income',
              subtitle: 'How you get paid and how much (after taxes).',
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final f in PayFrequency.values)
                      ChoiceChip(
                        label: Text(f.label),
                        selected: store.payFrequency == f,
                        showCheckmark: false,
                        onSelected: (_) => store.setPayFrequency(f),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _pay,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  decoration: InputDecoration(
                    labelText: store.payFrequency.amountLabel,
                    helperText: store.usesBalance
                        ? 'Money you have right now. Expenses are taken '
                              'straight from it, with no weekly or monthly '
                              'conversions.'
                        : 'After taxes',
                    helperMaxLines: 3,
                    prefixText: '\$ ',
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: _savePay,
                ),
                if (store.hasIncome) ...[
                  const SizedBox(height: 16),
                  _Breakdown(store: store),
                ],
              ],
            ),
            _Group(
              icon: Icons.account_balance_wallet_outlined,
              title: '2. Your budget',
              subtitle: 'Your own budget folders, and an optional estimate.',
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.map_outlined,
                    color: context.colors.expenseBlue,
                  ),
                  title: const Text('Edit Budget'),
                  subtitle: const Text('Go through the guided tour again'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => confirmEditBudget(context, store),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show my budget on home'),
                  subtitle: const Text(
                    'Your Budget folders, at the top of home',
                  ),
                  value: store.currentOnHome,
                  onChanged: store.setCurrentOnHome,
                ),
                if (store.currentOnHome)
                  SwitchListTile(
                    contentPadding: const EdgeInsets.only(left: 16),
                    title: const Text('Count it in my totals'),
                    subtitle: Text(
                      store.currentCounts
                          ? 'Counted in Monthly Expense and Remaining Income'
                          : 'Off — shown for reference only',
                    ),
                    value: store.currentCounts,
                    onChanged: store.setCurrentCounts,
                  ),
                Divider(color: context.colors.cardBorder, height: 24),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show Estimated Budget'),
                  subtitle: Text(
                    store.hasIncome
                        ? 'Adds a Budget tab that splits your income into '
                              'everyday categories for your household'
                        : 'Enter your income above to use this',
                  ),
                  value: store.showRecommended,
                  onChanged: store.hasIncome ? store.setShowRecommended : null,
                ),
                if (store.showRecommended && store.hasIncome) ...[
                  const SizedBox(height: 4),
                  HouseholdStepper(store: store),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Show Estimated Budget as a folder'),
                    subtitle: const Text('Read-only; it updates on its own'),
                    value: store.recommendedOnHome,
                    onChanged: store.setRecommendedOnHome,
                  ),
                  if (store.recommendedOnHome)
                    SwitchListTile(
                      contentPadding: const EdgeInsets.only(left: 16),
                      title: const Text('Count it in my totals'),
                      subtitle: Text(
                        store.recommendedCounts
                            ? 'Counted in Monthly Expense and Remaining '
                                  'Income'
                            : 'Off — shown as a guide only',
                      ),
                      value: store.recommendedCounts,
                      onChanged: store.setRecommendedCounts,
                    ),
                ],
              ],
            ),
            _Group(
              icon: Icons.home_outlined,
              title: '3. Home page',
              subtitle: 'Choose what shows on home.',
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    store.usesBalance
                        ? 'Show Remaining Balance'
                        : 'Show Remaining Income',
                  ),
                  subtitle: Text(
                    store.hasIncome
                        ? 'What\'s left after expenses and savings taken '
                              'from it'
                        : 'Enter your income above to use this',
                  ),
                  value: store.showWhatsLeft,
                  onChanged: store.hasIncome ? store.setShowWhatsLeft : null,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Show daily, weekly and yearly costs'),
                  subtitle: const Text(
                    'Under Monthly Expense, in their own amounts',
                  ),
                  value: store.showCycleCosts,
                  onChanged: store.setShowCycleCosts,
                ),
                for (final t in FolderType.containers)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Show ${t.label}'),
                    value: store.showsSection(t),
                    onChanged: (v) => store.setShowSection(t, v),
                  ),
              ],
            ),
            _Group(
              icon: Icons.visibility_outlined,
              title: '4. Look & accessibility',
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: Icon(
                    store.darkMode
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                  ),
                  title: const Text('Dark mode'),
                  subtitle: Text(store.darkMode ? 'On' : 'Off — light mode'),
                  value: store.darkMode,
                  onChanged: store.setDarkMode,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.accessibility_new),
                  title: const Text('Accessibility'),
                  subtitle: Text(
                    'Text size ${(store.textScale * 100).round()}% · '
                    'High contrast ${store.highContrast ? 'on' : 'off'}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AccessibilityPage(store: store),
                    ),
                  ),
                ),
              ],
            ),
            _Group(
              icon: Icons.help_outline,
              title: 'Help & about',
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.rate_review_outlined,
                    color: context.colors.expenseBlue,
                  ),
                  title: const Text('Send feedback'),
                  subtitle: const Text(
                    'Ideas, problems, anything you\'d change',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const FeedbackPage(),
                    ),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.auto_awesome_outlined),
                  title: const Text("What's New?"),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showWhatsNew(context),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.info_outline),
                  title: const Text('App Info'),
                  subtitle: const Text('About the app and your privacy'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AppInfoPage(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              leading: Icon(
                Icons.delete_forever_outlined,
                color: context.colors.negative,
              ),
              title: Text(
                'Clear all data',
                style: TextStyle(color: context.colors.negative, fontSize: 15),
              ),
              subtitle: const Text('Erases everything on this device'),
              onTap: () => confirmClearAllData(context, store),
            ),
          ],
        ),
      ),
    );
  }
}

/// "What you make" per week / paycheck / month / year, plus how much of it is
/// still free to budget each week and month.
class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, double amount, {Color? color}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: context.colors.muted, fontSize: 15),
            ),
          ),
          Text(
            money(amount),
            style: TextStyle(
              color: color ?? context.colors.text,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );

    final left = store.whatsLeft;
    final leftColor = left < 0
        ? context.colors.negative
        : context.colors.leftAmber;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: context.colors.row,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (store.usesBalance) ...[
            row('Current balance', store.income!),
            row('Expenses & savings', store.incomeUsed),
            Divider(color: context.colors.cardBorder, height: 20),
            row('Left after expenses', left, color: leftColor),
          ] else ...[
            row('Per week', store.weeklyIncome!),
            if (store.payFrequency == PayFrequency.biweekly)
              row('Per paycheck', store.payAmount!),
            row('Per month', store.income!),
            row('Per year', store.yearlyIncome!),
            Divider(color: context.colors.cardBorder, height: 20),
            row(
              'Left to budget / week',
              store.whatsLeftWeekly,
              color: leftColor,
            ),
            row('Left to budget / month', left, color: leftColor),
          ],
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 14, color: context.colors.muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  store.usesBalance
                      ? 'These numbers are estimates. Recurring bills are '
                            'counted at one month\'s cost.'
                      : 'These numbers are estimates. A month is counted '
                            'as 4 weekly or 2 bi-weekly paychecks, so a few '
                            'months a year (with an extra paycheck) give you '
                            'a little more.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: context.colors.muted,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Privacy disclaimer on the App Info page.
class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.section,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline, size: 18, color: c.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Your data stays with you. Nothing you enter is shared or sold. '
              'All information is saved only on this device, and it will be '
              'removed if the app is deleted or the browser cache / site data '
              'is cleared. The only thing the app reports is an anonymous '
              'visit count (whether this is a new or returning visit), so we '
              'know how many people use it. No amounts, names or other '
              'details are ever sent. Feedback you choose to send goes to a '
              'Google Form, and only what you type is shared.',
              style: TextStyle(fontSize: 12, height: 1.45, color: c.muted),
            ),
          ),
        ],
      ),
    );
  }
}

/// A titled card grouping related settings.
class _Group extends StatelessWidget {
  const _Group({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.children,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: c.section,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(icon, color: c.expenseBlue),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(subtitle!, style: TextStyle(color: c.textSecondary)),
              ],
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// About page reached from the quiet "App Info" row in settings.
class AppInfoPage extends StatelessWidget {
  const AppInfoPage({super.key});

  static const version = appReleaseNote == ''
      ? 'Version $appVersion'
      : 'Version $appVersion · $appReleaseNote';

  @override
  Widget build(BuildContext context) {
    final body = TextStyle(
      fontSize: 16,
      height: 1.5,
      color: context.colors.textSecondary,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('App Info')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        children: [
          Center(
            child: Image.asset(
              'assets/icon/logo_mark.png',
              width: 72,
              height: 72,
              color: context.colors.muted,
              semanticLabel: 'ExpencyView logo',
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'ExpencyView',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: context.colors.text,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.colors.section,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome to ExpencyView',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: context.colors.text,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'A passion project that started by fixing a problem I had '
                  'in my own life, and one shared by my family & friends.',
                  style: body,
                ),
                const SizedBox(height: 12),
                Text(
                  'For complete transparency: this app is designed by me, and '
                  'AI did most of the technical work. I am a computer science '
                  'student (2026), so I understand the functions and features '
                  'of this app, though I lacked the technical ability and '
                  'skills to bring it to life on my own.',
                  style: body,
                ),
                const SizedBox(height: 16),
                Text(
                  'For you, the user',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: context.colors.text,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'I intend to keep this app free forever and to respect your '
                  'privacy. I will never store or sell your data; all '
                  'information you enter is private.',
                  style: body,
                ),
                const SizedBox(height: 12),
                Text(
                  'I wish you the best, and I hope this app has helped with '
                  'managing your money.',
                  style: body,
                ),
                const SizedBox(height: 20),
                Text('Best regards,', style: body),
                const SizedBox(height: 2),
                Text(
                  'Kerziah Harris',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: context.colors.text,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const _PrivacyNote(),
          const SizedBox(height: 24),
          Text(
            version,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.colors.muted, fontSize: 13),
          ),
          Center(
            child: TextButton.icon(
              onPressed: () => showWhatsNew(context),
              icon: const Icon(Icons.auto_awesome_outlined, size: 18),
              label: const Text("What's New?"),
            ),
          ),
          Center(
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const FeedbackPage()),
              ),
              icon: const Icon(Icons.rate_review_outlined, size: 18),
              label: const Text('Send feedback'),
            ),
          ),
        ],
      ),
    );
  }
}
