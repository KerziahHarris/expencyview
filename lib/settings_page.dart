import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'accessibility.dart';
import 'business.dart';
import 'demo.dart';
import 'language_picker.dart';
import 'main.dart' show shareApp;
import 'share.dart' show kofiUrl;
import 'backup_page.dart';
import 'budget_page.dart';
import 'feedback_page.dart';
import 'models.dart';
import 'store.dart';
import 'theme.dart';
import 'tour.dart';
import 'welcome.dart';
import 'strings.dart';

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
      appBar: AppBar(title: Text(L.settings)),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              L.settingsIntro,
              style: TextStyle(color: context.colors.textSecondary),
            ),
            const SizedBox(height: 16),
            _Group(
              icon: Icons.tune_rounded,
              title: L.howYouUse,
              children: [
                const LanguagePicker(),
                const SizedBox(height: 12),
                for (final (m, icon, title, sub) in [
                  (
                    AppMode.personal,
                    Icons.person_outline_rounded,
                    L.modePersonal,
                    L.modePersonalShort,
                  ),
                  (
                    AppMode.business,
                    Icons.storefront_outlined,
                    L.modeBusiness,
                    L.modeBusinessShort,
                  ),
                  (
                    AppMode.both,
                    Icons.join_inner_rounded,
                    L.modeBoth,
                    L.modeBothShort,
                  ),
                ])
                  ListTile(
                    key: Key('settings-mode-${m.name}'),
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(icon),
                    title: Text(title),
                    subtitle: Text(sub),
                    selected: store.mode == m,
                    trailing: Icon(
                      store.mode == m
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                    ),
                    onTap: () => store.setMode(m),
                  ),
                if (store.mode == AppMode.both) ...[
                  const SizedBox(height: 8),
                  Text(
                    L.bothViewTitle,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<BothView>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: BothView.separate,
                        label: Text(L.bothSeparate),
                      ),
                      ButtonSegment(
                        value: BothView.merged,
                        label: Text(L.bothMerged),
                      ),
                    ],
                    selected: {store.bothView},
                    onSelectionChanged: (v) => store.setBothView(v.first),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    store.bothView == BothView.separate
                        ? L.bothSeparateSub
                        : L.bothMergedSub,
                    style: TextStyle(color: context.colors.textSecondary),
                  ),
                  if (store.bothView == BothView.merged) ...[
                    const SizedBox(height: 8),
                    Text(L.ownerShare(store.ownerPayShare.round())),
                    Slider(
                      value: store.ownerPayShare,
                      max: 100,
                      divisions: 20,
                      label: '${store.ownerPayShare.round()}%',
                      onChanged: store.setOwnerPayShare,
                    ),
                    if (store.payFromBusiness > 0)
                      Text(
                        L.payFromBusiness(money(store.payFromBusiness)),
                        style: TextStyle(color: context.colors.textSecondary),
                      ),
                  ],
                ],
                if (store.showsBusiness)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.storefront_outlined,
                      color: context.colors.expenseBlue,
                    ),
                    title: Text(L.businessSetup),
                    subtitle: Text(L.businessSetupSub),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => startBusinessTour(context, store),
                  ),
              ],
            ),
            if (store.showsPersonal) ...[
              _Group(
                icon: Icons.payments_outlined,
                title: L.yourIncome,
                subtitle: L.yourIncomeSub,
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
                          ? L.balanceHelper
                          : L.afterTaxes,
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
                title: L.yourBudget,
                subtitle: L.yourBudgetSub,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.map_outlined,
                      color: context.colors.expenseBlue,
                    ),
                    title: Text(L.editBudget),
                    subtitle: Text(L.editBudgetSub),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => confirmEditBudget(context, store),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(L.showMyBudget),
                    subtitle: Text(L.showMyBudgetSub),
                    value: store.currentOnHome,
                    onChanged: store.setCurrentOnHome,
                  ),
                  if (store.currentOnHome)
                    SwitchListTile(
                      contentPadding: const EdgeInsets.only(left: 16),
                      title: Text(L.countInTotals),
                      subtitle: Text(
                        store.currentCounts
                            ? L.countedInTotals
                            : L.offReferenceOnly,
                      ),
                      value: store.currentCounts,
                      onChanged: store.setCurrentCounts,
                    ),
                  Divider(color: context.colors.cardBorder, height: 24),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(L.showEstimatedBudget),
                    subtitle: Text(
                      store.hasIncome
                          ? L.showEstimatedBudgetSub
                          : L.enterIncomeFirst,
                    ),
                    value: store.showRecommended,
                    onChanged: store.hasIncome
                        ? store.setShowRecommended
                        : null,
                  ),
                  if (store.showRecommended && store.hasIncome) ...[
                    const SizedBox(height: 4),
                    HouseholdStepper(store: store),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(L.estimatedAsFolder),
                      subtitle: Text(L.readOnlyUpdates),
                      value: store.recommendedOnHome,
                      onChanged: store.setRecommendedOnHome,
                    ),
                    if (store.recommendedOnHome)
                      SwitchListTile(
                        contentPadding: const EdgeInsets.only(left: 16),
                        title: Text(L.countInTotals),
                        subtitle: Text(
                          store.recommendedCounts
                              ? L.countedInTotals
                              : L.offGuideOnly,
                        ),
                        value: store.recommendedCounts,
                        onChanged: store.setRecommendedCounts,
                      ),
                  ],
                ],
              ),
              _Group(
                icon: Icons.home_outlined,
                title: L.homePageSection,
                subtitle: L.homePageSub,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      store.usesBalance
                          ? L.showRemainingBalance
                          : L.showRemainingIncome,
                    ),
                    subtitle: Text(
                      store.hasIncome ? L.whatsLeftSub : L.enterIncomeFirst,
                    ),
                    value: store.showWhatsLeft,
                    onChanged: store.hasIncome ? store.setShowWhatsLeft : null,
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(L.showCycleCosts),
                    subtitle: Text(L.showCycleCostsSub),
                    value: store.showCycleCosts,
                    onChanged: store.setShowCycleCosts,
                  ),
                  for (final t in FolderType.containers)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(L.showSection(t.label)),
                      value: store.showsSection(t),
                      onChanged: (v) => store.setShowSection(t, v),
                    ),
                ],
              ),
            ],
            _Group(
              icon: Icons.visibility_outlined,
              title: L.lookSection,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: Icon(
                    store.darkMode
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                  ),
                  title: Text(L.darkMode),
                  subtitle: Text(store.darkMode ? L.on : L.offLightMode),
                  value: store.darkMode,
                  onChanged: store.setDarkMode,
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.accessibility_new),
                  title: Text(L.accessibility),
                  subtitle: Text(
                    L.accessibilitySub(
                      (store.textScale * 100).round(),
                      store.highContrast ? L.onLower : L.offLower,
                    ),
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
              title: L.helpAbout,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.rate_review_outlined,
                    color: context.colors.expenseBlue,
                  ),
                  title: Text(L.sendFeedback),
                  subtitle: Text(L.sendFeedbackSub),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const FeedbackPage(),
                    ),
                  ),
                ),
                if (!store.isDemo)
                  ListTile(
                    key: const Key('settings-demo'),
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.play_lesson_outlined),
                    title: Text(L.tryDemoLink),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => openDemoIntro(context),
                  ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.ios_share_rounded),
                  title: Text(L.shareApp),
                  subtitle: Text(L.shareAppSub),
                  onTap: () => shareApp(context),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.lock_outline),
                  title: Text(L.backupTitle),
                  subtitle: Text(store.isDemo ? L.offInDemo : L.backupSub),
                  enabled: !store.isDemo,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BackupPage(store: store),
                    ),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.auto_awesome_outlined),
                  title: Text(L.whatsNewQ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showWhatsNew(context),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.info_outline),
                  title: Text(L.appInfo),
                  subtitle: Text(L.appInfoSub),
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
                L.clearAllData,
                style: TextStyle(color: context.colors.negative, fontSize: 15),
              ),
              subtitle: Text(L.clearAllDataSub),
              onTap: () => confirmClearAllData(context, store),
            ),
            if (kofiUrl.isNotEmpty)
              Center(
                child: TextButton.icon(
                  onPressed: () => launchUrl(
                    Uri.parse(kofiUrl),
                    webOnlyWindowName: '_blank',
                  ),
                  icon: const Icon(Icons.coffee_outlined, size: 18),
                  label: Text(
                    L.supportKofi,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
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
        : context.colors.savingsGreen;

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
            row(L.currentBalance, store.income!),
            row(L.expensesAndSavings, store.incomeUsed),
            Divider(color: context.colors.cardBorder, height: 20),
            row(L.leftAfterExpenses, left, color: leftColor),
          ] else ...[
            row(L.perWeek, store.weeklyIncome!),
            if (store.payFrequency == PayFrequency.biweekly)
              row(L.perPaycheck, store.payAmount!),
            row(L.perMonth, store.income!),
            row(L.perYear, store.yearlyIncome!),
            Divider(color: context.colors.cardBorder, height: 20),
            row(L.leftToBudgetWeek, store.whatsLeftWeekly, color: leftColor),
            row(L.leftToBudgetMonth, left, color: leftColor),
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
                      ? L.estimatesBalanceNote
                      : L.estimatesPayNote,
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
              L.privacyNote,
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

  static final version = appReleaseNote == ''
      ? L.versionLabel(appVersion)
      : L.versionWithNote(appVersion, appReleaseNote);

  @override
  Widget build(BuildContext context) {
    final body = TextStyle(
      fontSize: 16,
      height: 1.5,
      color: context.colors.textSecondary,
    );
    return Scaffold(
      appBar: AppBar(title: Text(L.appInfo)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        children: [
          Center(
            child: Image.asset(
              'assets/icon/logo_mark.png',
              width: 72,
              height: 72,
              color: context.colors.muted,
              semanticLabel: L.logoLabel,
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
                  L.welcomeTitle,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: context.colors.text,
                  ),
                ),
                const SizedBox(height: 12),
                Text(L.aboutPassion, style: body),
                const SizedBox(height: 12),
                Text(L.aboutTransparency, style: body),
                const SizedBox(height: 16),
                Text(
                  L.aboutForYou,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: context.colors.text,
                  ),
                ),
                const SizedBox(height: 6),
                Text(L.aboutFree, style: body),
                const SizedBox(height: 12),
                Text(L.aboutWish, style: body),
                const SizedBox(height: 20),
                Text(L.bestRegards, style: body),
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
              label: Text(L.whatsNewQ),
            ),
          ),
          Center(
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const FeedbackPage()),
              ),
              icon: const Icon(Icons.rate_review_outlined, size: 18),
              label: Text(L.sendFeedback),
            ),
          ),
        ],
      ),
    );
  }
}
