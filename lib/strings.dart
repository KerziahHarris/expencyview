/// All UI text. Widgets use `L.someText`; add new text here, never
/// inline. Text with values is a function with {placeholders}, e.g.
/// `L.removesIn(3, date)`. Translations live in strings_es.dart, keyed
/// by the same names; anything missing there falls back to English.
library;

import 'strings_es.dart';

enum AppLanguage { en, es }

class L {
  L._();

  /// Set by the app from the saved language setting.
  static AppLanguage lang = AppLanguage.en;
  static bool get isSpanish => lang == AppLanguage.es;

  static String _t(String key, String en) =>
      isSpanish ? (esStrings[key] ?? en) : en;

  static String _f(String key, String en, Map<String, String> values) {
    var text = _t(key, en);
    values.forEach((k, v) => text = text.replaceAll('{$k}', v));
    return text;
  }

  // ---- App shell ----
  static String get appName => _t('appName', 'ExpencyView');
  static String get tabHome => _t('tabHome', 'Home');
  static String get settings => _t('settings', 'Settings');
  static String get moreTabs => _t('moreTabs', 'More');
  static String get skip => _t('skip', 'Skip');
  static String get done => _t('done', 'Done');
  static String get next => _t('next', 'Next');
  static String stepOf(int step, int total) =>
      _f('stepOf', '{step} of {total}', {'step': '$step', 'total': '$total'});
  static String get learnTourPathTitle =>
      _t('learnTourPathTitle', 'Learn: a guided path');
  static String get learnTourPathText => _t(
    'learnTourPathText',
    'Three steps: plug the leaks, build a safety cushion, then grow what\'s left. Tap a step at the top to jump to it.',
  );
  static String get learnTourLessonTitle =>
      _t('learnTourLessonTitle', 'One lesson at a time');
  static String get learnTourLessonText => _t(
    'learnTourLessonText',
    'Each lesson shows a real dollar example. Open "Try your numbers" to use your own, then tap Next to keep going.',
  );
  static String get tabCalculator => _t('tabCalculator', 'Calculator');
  static String get learnTourCalcText => _t(
    'learnTourCalcText',
    'Check what a loan really costs before you sign, see how savings grow, or look up a money word.',
  );
  static String get learnTourSwipeTitle =>
      _t('learnTourSwipeTitle', 'Swipe to move around');
  static String get learnTourSwipeText => _t(
    'learnTourSwipeText',
    'Swipe left or right to change pages. Everything here is an estimate for learning, not financial advice.',
  );

  // ---- Accessibility ----
  static String get accessibility => _t('accessibility', 'Accessibility');
  static String textSizeSmaller(int pct) =>
      _f('textSizeSmaller', 'Smaller ({pct}%)', {'pct': '$pct'});
  static String textSizeStandard(int pct) =>
      _f('textSizeStandard', 'Standard ({pct}%)', {'pct': '$pct'});
  static String textSizeLarge(int pct) =>
      _f('textSizeLarge', 'Large ({pct}%)', {'pct': '$pct'});
  static String textSizeExtraLarge(int pct) =>
      _f('textSizeExtraLarge', 'Extra large ({pct}%)', {'pct': '$pct'});
  static String get textSize => _t('textSize', 'Text size');
  static String get preview => _t('preview', 'Preview');
  static String get rent => _t('rent', 'Rent');
  static String get previewSubtitle =>
      _t('previewSubtitle', 'Housing · due every month');
  static String get textSizeApplyHint =>
      _t('textSizeApplyHint', 'Changes apply when you let go of the slider.');
  static String get reset => _t('reset', 'Reset');
  static String get darkMode => _t('darkMode', 'Dark mode');
  static String get darkModeOn =>
      _t('darkModeOn', 'On: light text on a dark background');
  static String get darkModeOff => _t('darkModeOff', 'Off: light mode');
  static String get highContrast => _t('highContrast', 'High contrast');
  static String get highContrastOn =>
      _t('highContrastOn', 'On: stronger colors, easier to tell apart');
  static String get highContrastOff =>
      _t('highContrastOff', 'Off: standard, softer colors');

  // ---- Chart ----
  static String get estimatedBudget =>
      _t('estimatedBudget', 'Estimated Budget');
  static String get remainingBalanceLower =>
      _t('remainingBalanceLower', 'Remaining balance');
  static String get remainingIncomeLower =>
      _t('remainingIncomeLower', 'Remaining income');
  static String get whereMoneyGoes =>
      _t('whereMoneyGoes', 'Where your money goes');
  static String chartBalance(String amount) =>
      _f('chartBalance', 'Balance {amount}', {'amount': amount});
  static String chartIncome(String month, String week) => _f(
    'chartIncome',
    'Income {month} / month · {week} / week',
    {'month': month, 'week': week},
  );
  static String get chartEmpty =>
      _t('chartEmpty', 'Add some expenses to see the chart.');
  static String overIncomeBy(String amount) => _f(
    'overIncomeBy',
    'Spending is over income by {amount}',
    {'amount': amount},
  );

  // ---- Feedback ----
  static String get sendFeedback => _t('sendFeedback', 'Send feedback');
  static String get feedbackIntro => _t(
    'feedbackIntro',
    'Ideas, problems, anything you\'d change. It takes about a minute and no account is needed.',
  );
  static String get feedbackPrivacy => _t(
    'feedbackPrivacy',
    'Sent to a Google Form. Only what you type is shared.',
  );
  static String get newTab => _t('newTab', 'New tab');

  // ---- Wide screen ----
  static String get wideChartHint => _t(
    'wideChartHint',
    'Add your income in Settings to see a chart of where it goes.',
  );
  static String get atAGlance => _t('atAGlance', 'At a glance');
  static String get glanceNoIncome => _t(
    'glanceNoIncome',
    'Add your income in Settings to see how much is used and left.',
  );
  static String percentUsedLabel(int pct) =>
      _f('percentUsedLabel', '{pct} percent used', {'pct': '$pct'});
  static String get expenses => _t('expenses', 'Expenses');
  static String get savingEachMonth =>
      _t('savingEachMonth', 'Saving each month');
  static String get left => _t('left', 'Left');
  static String get leftThisMonth => _t('leftThisMonth', 'Left this month');
  static String get leftEachWeek => _t('leftEachWeek', 'Left each week');
  static String get keepLearning => _t('keepLearning', 'Keep learning');
  static String lessonsOpened(int seen, int total) => _f(
    'lessonsOpened',
    '{seen} of {total} lessons opened',
    {'seen': '$seen', 'total': '$total'},
  );
  static String get startLearning => _t('startLearning', 'Start learning');
  static String get continueLabel => _t('continueLabel', 'Continue');
  static String get wordOfDay => _t('wordOfDay', 'Money word of the day');
  static String balanceUsed(int pct) =>
      _f('balanceUsed', '{pct}% of your balance is used', {'pct': '$pct'});
  static String incomeUsed(int pct) =>
      _f('incomeUsed', '{pct}% of your income is used', {'pct': '$pct'});

  // ---- Welcome, update and What's New ----
  static String get logoLabel => _t('logoLabel', 'ExpencyView logo');
  static String get welcomeTitle =>
      _t('welcomeTitle', 'Welcome to ExpencyView');
  static String get welcomeTagline =>
      _t('welcomeTagline', 'A place to view your expenses.');
  static String get welcomeTourIntro => _t(
    'welcomeTourIntro',
    'New here? The guided tour walks you through your income, home, everyday needs, getting around, wants and savings, one simple step at a time. It takes about 5 minutes, and you can skip any step.',
  );
  static String get startGuidedTour =>
      _t('startGuidedTour', 'Start the guided tour');
  static String get skipForNow => _t('skipForNow', 'Skip for now');
  static String get clearAllDataQ => _t('clearAllDataQ', 'Clear all data?');
  static String get clearAllDataText => _t(
    'clearAllDataText',
    'Are you sure? This permanently deletes your income, expenses, savings, subscriptions, budgets and settings from this device. It can\'t be undone.',
  );
  static String get cancel => _t('cancel', 'Cancel');
  static String get clearEverything =>
      _t('clearEverything', 'Clear everything');
  static String get appUpdated =>
      _t('appUpdated', 'ExpencyView has been updated');
  static String get updateLearn => _t(
    'updateLearn',
    'Learn: short money lessons you can try with your numbers',
  );
  static String get updateCalculator => _t(
    'updateCalculator',
    'Calculator: see how savings grow and what loans really cost',
  );
  static String get updateSwipe =>
      _t('updateSwipe', 'Swipe left or right to move between pages');
  static String get updateEasier => _t(
    'updateEasier',
    'Easier to read: larger buttons, bigger text and a High contrast option',
  );
  static String get takeLearnTour => _t('takeLearnTour', 'Take the Learn tour');
  static String get tryNewTour => _t('tryNewTour', 'Try the new guided tour');
  static String get startFresh =>
      _t('startFresh', 'Start fresh (reset my data)');
  static String get maybeLater => _t('maybeLater', 'Maybe later');
  static String get tabLearn => _t('tabLearn', 'Learn');
  static String get newLearnText => _t(
    'newLearnText',
    'A guided path in 3 steps: short lessons on credit cards, car loans, savings and rising prices. Try each one with your own numbers.',
  );
  static String get newCalcText => _t(
    'newCalcText',
    'See what a loan really costs, how savings grow over time, and look up money words.',
  );
  static String get newWideTitle =>
      _t('newWideTitle', 'Made for bigger screens');
  static String get newWideText => _t(
    'newWideText',
    'On a laptop or desktop, your chart, a quick summary and your Learn progress sit beside the home page.',
  );
  static String get newSwipeTitle => _t('newSwipeTitle', 'Swipe between pages');
  static String get newSwipeText => _t(
    'newSwipeText',
    'Swipe left or right to change pages. Swipe from the left edge to leave Settings.',
  );
  static String get newEasierTitle => _t('newEasierTitle', 'Easier to read');
  static String get newEasierText => _t(
    'newEasierText',
    'Larger buttons, text that can grow up to 200%, and a High contrast option (Settings → Accessibility).',
  );
  static String get newFeedbackText => _t(
    'newFeedbackText',
    'Tell us what to improve, right inside the app (Settings → Send feedback).',
  );
  static String get gotIt => _t('gotIt', 'Got it');
  static String get tabChart => _t('tabChart', 'Chart');
  static String get tabBudget => _t('tabBudget', 'Budget');
  static String get whatsNewQ => _t('whatsNewQ', 'What\'s New?');
  static String whatsNewInVersion(String version) => _f(
    'whatsNewInVersion',
    'What\'s new in version {version}',
    {'version': version},
  );
  static String whatsNewIn(String version) =>
      _f('whatsNewIn', 'What\'s New in {version}', {'version': version});

  // ---- Home ----
  static String get balance => _t('balance', 'Balance');
  static String get income => _t('income', 'Income');
  static String get monthlyExpense => _t('monthlyExpense', 'Monthly Expense');
  static String get remainingBalance =>
      _t('remainingBalance', 'Remaining Balance');
  static String get remainingIncome =>
      _t('remainingIncome', 'Remaining Income');
  static String perWeekAmount(String amount) =>
      _f('perWeekAmount', '{amount} per week', {'amount': amount});
  static String get savings => _t('savings', 'Savings');
  static String get pausedNotCounted =>
      _t('pausedNotCounted', 'Paused · not counted');
  static String get editBudget => _t('editBudget', 'Edit Budget');
  static String get budgetEmptyHint => _t(
    'budgetEmptyHint',
    'Tap Edit Budget to build your budget with the guided tour',
  );
  static String get otherExpenses => _t('otherExpenses', 'Other Expenses');
  static String inAYear(String amount) =>
      _f('inAYear', 'In a year: {amount}', {'amount': amount});
  static String get expensesEmptyHint => _t(
    'expensesEmptyHint',
    'Tap Add for a new expense or a folder (e.g. Bills, Car)',
  );
  static String get savingsEmptyHint =>
      _t('savingsEmptyHint', 'Tap Add for a new savings item or a folder');
  static String get allHidden => _t(
    'allHidden',
    'All containers are hidden. Turn them back on in Settings.',
  );
  static String get perWeekShort => _t('perWeekShort', ' / wk   ');
  static String get perMonthShort => _t('perMonthShort', ' / mo');
  static String resumeFolder(String name) =>
      _f('resumeFolder', 'Resume {name}', {'name': name});
  static String pauseFolder(String name) =>
      _f('pauseFolder', 'Pause {name}', {'name': name});
  static String addToFolder(String name) =>
      _f('addToFolder', 'Add to {name}', {'name': name});
  static String get folderOptions => _t('folderOptions', 'Folder options');
  static String get editFolder => _t('editFolder', 'Edit folder');
  static String get deleteFolder => _t('deleteFolder', 'Delete folder');
  static String get folderEmpty =>
      _t('folderEmpty', 'Empty — tap + to add one');
  static String get paused => _t('paused', 'Paused');
  static String get removesToday => _t('removesToday', 'Removes today');
  static String get removesTomorrow =>
      _t('removesTomorrow', 'Removes tomorrow');
  static String removesIn(int days, String date) => _f(
    'removesIn',
    'Removes in {days} days · {date}',
    {'days': '$days', 'date': date},
  );
  static String savedAmount(String amount) =>
      _f('savedAmount', 'Saved {amount}', {'amount': amount});
  static String get fromIncome => _t('fromIncome', 'From income');
  static String aboutPerMonth(String amount) =>
      _f('aboutPerMonth', '≈ {amount} / mo', {'amount': amount});
  static String estimatedBudgetTotal(String amount) => _f(
    'estimatedBudgetTotal',
    'Estimated Budget · {amount}',
    {'amount': amount},
  );
  static String get counted => _t('counted', 'Counted');
  static String get guide => _t('guide', 'Guide');
  static String get readOnlyChangeInSettings =>
      _t('readOnlyChangeInSettings', 'Read-only · change it in Settings');
  static String get switchOffTracked => _t(
    'switchOffTracked',
    'Switch off anything you already track in your own folders so it isn\'t counted twice.',
  );
  static String get subscriptionsEmptyHint => _t(
    'subscriptionsEmptyHint',
    'Tap Add to add one (e.g. Netflix, Spotify)',
  );
  static String get add => _t('add', 'Add');

  // ---- Backup ----
  static String atLeastChars(int n) =>
      _f('atLeastChars', 'At least {n} characters', {'n': '$n'});
  static String get passphrasesDontMatch =>
      _t('passphrasesDontMatch', 'Passphrases don\'t match');
  static String get tickToConfirm =>
      _t('tickToConfirm', 'Tick the box to confirm');
  static String get backupSaved =>
      _t('backupSaved', 'Backup saved to your downloads.');
  static String get backupRestored => _t('backupRestored', 'Backup restored.');
  static String get replaceDataQ => _t('replaceDataQ', 'Replace your data?');
  static String backupSummary(int folders, int items) => _f(
    'backupSummary',
    'This backup has {folders} folders and {items} items',
    {'folders': '$folders', 'items': '$items'},
  );
  static String get backupPlusBusiness =>
      _t('backupPlusBusiness', ', plus business data');
  static String backupSavedOn(String date) =>
      _f('backupSavedOn', ', saved {date}', {'date': date});
  static String get backupReplaceWarning => _t(
    'backupReplaceWarning',
    '\n\nEverything on this device will be replaced with it.',
  );
  static String get replace => _t('replace', 'Replace');
  static String get backupTitle => _t('backupTitle', 'Back up & restore');
  static String get backupIntro => _t(
    'backupIntro',
    'Your data lives only in this browser. A backup file lets you move it to another device or keep it safe. It\'s locked with a passphrase you choose.',
  );
  static String get saveBackup => _t('saveBackup', 'Save a backup');
  static String get passphraseLabel =>
      _t('passphraseLabel', 'Passphrase (8+ characters)');
  static String get typeItAgain => _t('typeItAgain', 'Type it again');
  static String get passphraseWarning => _t(
    'passphraseWarning',
    'Write your passphrase down. It is never saved, and if you lose it, nobody (not even the app\'s maker) can open the backup.',
  );
  static String get passphraseUnderstood => _t(
    'passphraseUnderstood',
    'I understand a lost passphrase can\'t be recovered',
  );
  static String get notWithSample =>
      _t('notWithSample', 'Not available with sample data');
  static String get saveBackupFile => _t('saveBackupFile', 'Save backup file');
  static String get restoreBackup => _t('restoreBackup', 'Restore a backup');
  static String get restoreIntro => _t(
    'restoreIntro',
    'Replaces everything on this device. You\'ll see what\'s in the file and confirm first.',
  );
  static String get backupPassphrase =>
      _t('backupPassphrase', 'Backup passphrase');
  static String get chooseBackupFile =>
      _t('chooseBackupFile', 'Choose backup file');

  // ---- Settings ----
  static String get settingsIntro =>
      _t('settingsIntro', 'Set up your money first, then choose what you see.');
  static String get yourIncome => _t('yourIncome', '1. Your income');
  static String get yourIncomeSub =>
      _t('yourIncomeSub', 'How you get paid and how much (after taxes).');
  static String get balanceHelper => _t(
    'balanceHelper',
    'Money you have right now. Expenses are taken straight from it, with no weekly or monthly conversions.',
  );
  static String get afterTaxes => _t('afterTaxes', 'After taxes');
  static String get yourBudget => _t('yourBudget', '2. Your budget');
  static String get yourBudgetSub =>
      _t('yourBudgetSub', 'Your own budget folders, and an optional estimate.');
  static String get editBudgetSub =>
      _t('editBudgetSub', 'Go through the guided tour again');
  static String get showMyBudget =>
      _t('showMyBudget', 'Show my budget on home');
  static String get showMyBudgetSub =>
      _t('showMyBudgetSub', 'Your Budget folders, at the top of home');
  static String get countInTotals =>
      _t('countInTotals', 'Count it in my totals');
  static String get countedInTotals =>
      _t('countedInTotals', 'Counted in Monthly Expense and Remaining Income');
  static String get offReferenceOnly =>
      _t('offReferenceOnly', 'Off — shown for reference only');
  static String get showEstimatedBudget =>
      _t('showEstimatedBudget', 'Show Estimated Budget');
  static String get showEstimatedBudgetSub => _t(
    'showEstimatedBudgetSub',
    'Adds a Budget tab that splits your income into everyday categories for your household',
  );
  static String get enterIncomeFirst =>
      _t('enterIncomeFirst', 'Enter your income above to use this');
  static String get estimatedAsFolder =>
      _t('estimatedAsFolder', 'Show Estimated Budget as a folder');
  static String get readOnlyUpdates =>
      _t('readOnlyUpdates', 'Read-only; it updates on its own');
  static String get offGuideOnly =>
      _t('offGuideOnly', 'Off — shown as a guide only');
  static String get homePageSection => _t('homePageSection', '3. Home page');
  static String get homePageSub =>
      _t('homePageSub', 'Choose what shows on home.');
  static String get showRemainingBalance =>
      _t('showRemainingBalance', 'Show Remaining Balance');
  static String get showRemainingIncome =>
      _t('showRemainingIncome', 'Show Remaining Income');
  static String get whatsLeftSub => _t(
    'whatsLeftSub',
    'What\'s left after expenses and savings taken from it',
  );
  static String get showCycleCosts =>
      _t('showCycleCosts', 'Show daily, weekly and yearly costs');
  static String get showCycleCostsSub =>
      _t('showCycleCostsSub', 'Under Monthly Expense, in their own amounts');
  static String showSection(String name) =>
      _f('showSection', 'Show {name}', {'name': name});
  static String get lookSection => _t('lookSection', '4. Look & accessibility');
  static String get on => _t('on', 'On');
  static String get offLightMode => _t('offLightMode', 'Off — light mode');
  static String accessibilitySub(int size, String contrast) => _f(
    'accessibilitySub',
    'Text size {size}% · High contrast {contrast}',
    {'size': '$size', 'contrast': contrast},
  );
  static String get onLower => _t('onLower', 'on');
  static String get offLower => _t('offLower', 'off');
  static String get helpAbout => _t('helpAbout', 'Help & about');
  static String get sendFeedbackSub =>
      _t('sendFeedbackSub', 'Ideas, problems, anything you\'d change');
  static String get backupSub =>
      _t('backupSub', 'Encrypted file you can move or keep');
  static String get appInfo => _t('appInfo', 'App Info');
  static String get appInfoSub =>
      _t('appInfoSub', 'About the app and your privacy');
  static String get clearAllData => _t('clearAllData', 'Clear all data');
  static String get clearAllDataSub =>
      _t('clearAllDataSub', 'Erases everything on this device');
  static String get currentBalance => _t('currentBalance', 'Current balance');
  static String get expensesAndSavings =>
      _t('expensesAndSavings', 'Expenses & savings');
  static String get leftAfterExpenses =>
      _t('leftAfterExpenses', 'Left after expenses');
  static String get perWeek => _t('perWeek', 'Per week');
  static String get perPaycheck => _t('perPaycheck', 'Per paycheck');
  static String get perMonth => _t('perMonth', 'Per month');
  static String get perYear => _t('perYear', 'Per year');
  static String get leftToBudgetWeek =>
      _t('leftToBudgetWeek', 'Left to budget / week');
  static String get leftToBudgetMonth =>
      _t('leftToBudgetMonth', 'Left to budget / month');
  static String get estimatesBalanceNote => _t(
    'estimatesBalanceNote',
    'These numbers are estimates. Recurring bills are counted at one month\'s cost.',
  );
  static String get estimatesPayNote => _t(
    'estimatesPayNote',
    'These numbers are estimates. A month is counted as 4 weekly or 2 bi-weekly paychecks, so a few months a year (with an extra paycheck) give you a little more.',
  );
  static String get privacyNote => _t(
    'privacyNote',
    'Your data stays with you. Nothing you enter is shared or sold. All information is saved only on this device, and it will be removed if the app is deleted or the browser cache / site data is cleared. The only thing the app reports is an anonymous visit count (whether this is a new or returning visit), so we know how many people use it. No amounts, names or other details are ever sent. Feedback you choose to send goes to a Google Form, and only what you type is shared.',
  );
  static String versionLabel(String version) =>
      _f('versionLabel', 'Version {version}', {'version': version});
  static String get aboutPassion => _t(
    'aboutPassion',
    'A passion project that started by fixing a problem I had in my own life, and one shared by my family & friends.',
  );
  static String get aboutTransparency => _t(
    'aboutTransparency',
    'For complete transparency: this app is designed by me, and AI did most of the technical work. I am a computer science student (2026), so I understand the functions and features of this app, though I lacked the technical ability and skills to bring it to life on my own.',
  );
  static String get aboutForYou => _t('aboutForYou', 'For you, the user');
  static String get aboutFree => _t(
    'aboutFree',
    'I intend to keep this app free forever and to respect your privacy. I will never store or sell your data; all information you enter is private.',
  );
  static String get aboutWish => _t(
    'aboutWish',
    'I wish you the best, and I hope this app has helped with managing your money.',
  );
  static String get bestRegards => _t('bestRegards', 'Best regards,');

  // ---- Editors ----
  static String get newExpense => _t('newExpense', 'New expense');
  static String get newSavings => _t('newSavings', 'New savings');
  static String get newSubscription =>
      _t('newSubscription', 'New subscription');
  static String get newBudgetItem => _t('newBudgetItem', 'New budget item');
  static String get newFolder => _t('newFolder', 'New folder');
  static String deleteFolderQ(String name) =>
      _f('deleteFolderQ', 'Delete "{name}"?', {'name': name});
  static String get folderIsEmpty =>
      _t('folderIsEmpty', 'This folder is empty.');
  static String deleteFolderItems(int count) => _f(
    'deleteFolderItems',
    'This also deletes the {count} items inside it. This can\'t be undone.',
    {'count': '$count'},
  );
  static String get delete => _t('delete', 'Delete');
  static String get save => _t('save', 'Save');
  static String get folderSettings => _t('folderSettings', 'Folder settings');
  static String get folderName => _t('folderName', 'Folder name');
  static String get expense => _t('expense', 'Expense');
  static String get howItShowsOnHome =>
      _t('howItShowsOnHome', 'How it shows on home');
  static String get showCostOnHome =>
      _t('showCostOnHome', 'Show cost on home page');
  static String get showAsSeparate =>
      _t('showAsSeparate', 'Show as a separate container');
  static String get showAsSeparateSub =>
      _t('showAsSeparateSub', 'Gets its own card at the top of home');
  static String get enterNameAmount =>
      _t('enterNameAmount', 'Enter a name and a valid amount');
  static String get enterWholeDays =>
      _t('enterWholeDays', 'Enter a whole number of days (1 or more)');
  static String get leaveBlankKeep =>
      _t('leaveBlankKeep', 'Leave blank to keep it until you delete it');
  static String removesItselfOn(String date) =>
      _f('removesItselfOn', 'Removes itself on {date}', {'date': date});
  static String editItem(String name) =>
      _f('editItem', 'Edit {name}', {'name': name});
  static String get name => _t('name', 'Name');
  static String get price => _t('price', 'Price');
  static String get amountPerMonth => _t('amountPerMonth', 'Amount per month');
  static String get amount => _t('amount', 'Amount');
  static String get savedSoFar => _t('savedSoFar', 'Saved so far (optional)');
  static String get savedSoFarHelp =>
      _t('savedSoFarHelp', 'Used to show how much you\'ll have in a year');
  static String get billed => _t('billed', 'Billed');
  static String get howOften => _t('howOften', 'How often');
  static String countedAsMonth(String amount) =>
      _f('countedAsMonth', 'Counted as {amount} a month', {'amount': amount});
  static String get removeAfterDays =>
      _t('removeAfterDays', 'Remove after (days)');
  static String get fromMyIncome =>
      _t('fromMyIncome', 'Comes out of my income');
  static String get fromMyIncomeSub =>
      _t('fromMyIncomeSub', 'Subtracts this from Remaining Income');
  static String get alsoMonthly =>
      _t('alsoMonthly', 'Also count as a monthly expense');
  static String get alsoMonthlySub =>
      _t('alsoMonthlySub', 'Adds this to the Monthly Expense total');
  static String get pausedSub =>
      _t('pausedSub', 'Keeps it listed but leaves it out of totals');

  // ---- Calculator ----
  static String get calcIntro =>
      _t('calcIntro', 'Type in real numbers and see what changes.');
  static String get loanCost => _t('loanCost', 'Loan cost');
  static String get growSavings => _t('growSavings', 'Grow savings');
  static String get wordLookup => _t('wordLookup', 'Word lookup');
  static String whatIfRate(String rate, String label) => _f(
    'whatIfRate',
    'What if {rate}% ({label})',
    {'rate': rate, 'label': label},
  );
  static String get illAdd => _t('illAdd', 'I\'ll add');
  static String get alreadySaved => _t('alreadySaved', 'Already saved');
  static String get howOftenAdd =>
      _t('howOftenAdd', 'How often will you add to it?');
  static String get snowball => _t('snowball', 'Snowball (compound)');
  static String get flat => _t('flat', 'Flat (simple)');
  static String inYears(int years, String amount) => _f(
    'inYears',
    'In {years} years: {amount}',
    {'years': '$years', 'amount': amount},
  );
  static String get yourMoneyIn => _t('yourMoneyIn', 'Your money in');
  static String get freeGrowth => _t('freeGrowth', 'Free growth');
  static String growSummary(
    String amount,
    String cadence,
    String rate,
    int years,
    String total,
  ) => _f(
    'growSummary',
    'Adding {amount} {cadence} at {rate}% for {years} years grows to {total}.',
    {
      'amount': amount,
      'cadence': cadence,
      'rate': rate,
      'years': '$years',
      'total': total,
    },
  );
  static String yourPlan(String rate) =>
      _f('yourPlan', 'Your plan ({rate}%)', {'rate': rate});
  static String get benchmarkNote => _t(
    'benchmarkNote',
    'Dotted and dashed lines are hypothetical benchmark examples from national averages, not a recommendation. Rates, rising prices and taxes vary, and investments can lose value.',
  );
  static String tapToLearn(String name) =>
      _f('tapToLearn', 'Tap to learn: {name}', {'name': name});
  static String get amountBorrow => _t('amountBorrow', 'Amount you\'d borrow');
  static String get apr => _t('apr', 'Yearly borrowing cost (APR)');
  static String get loanLength => _t('loanLength', 'Loan length');
  static String get eachMonth => _t('eachMonth', 'Each month');
  static String get totalYouPay => _t('totalYouPay', 'Total you pay');
  static String loanSummary(
    String amount,
    String rate,
    int months,
    String total,
    String interest,
  ) => _f(
    'loanSummary',
    'Borrowing {amount} at {rate}% for {months} months costs {total} in total, including {interest} interest.',
    {
      'amount': amount,
      'rate': rate,
      'months': '$months',
      'total': total,
      'interest': interest,
    },
  );
  static String get borrowed => _t('borrowed', 'Borrowed');
  static String monthsCount(int months) =>
      _f('monthsCount', '{months} months', {'months': '$months'});
  static String aMonth(String amount) =>
      _f('aMonth', '{amount} a month', {'amount': amount});
  static String stretchNote(int months, String lower, String more) => _f(
    'stretchNote',
    'Stretching to {months} months lowers the bill by {lower} a month but costs {more} more.',
    {'months': '$months', 'lower': lower, 'more': more},
  );
  static String get loanFeesNote => _t(
    'loanFeesNote',
    'Sales tax, title, and lender or dealer fees are not included.',
  );
  static String get wordHint =>
      _t('wordHint', 'Type a word you heard (e.g. APR, teaser)');
  static String get noMatch => _t('noMatch', 'No match. Try a shorter word.');
  static String get deleteFolderItem => _t(
    'deleteFolderItem',
    'This also deletes the 1 item inside it. This can\'t be undone.',
  );
  static String get forOneYear => _t('forOneYear', 'For 1 year');
  static String forYears(int years) =>
      _f('forYears', 'For {years} years', {'years': '$years'});

  // ---- Models ----
  static String get subscriptions => _t('subscriptions', 'Subscriptions');
  static String get monthly => _t('monthly', 'Monthly');
  static String get weekly => _t('weekly', 'Weekly');
  static String get biweekly => _t('biweekly', 'Bi-weekly');
  static String get salary => _t('salary', 'Salary');
  static String get monthlyIncome => _t('monthlyIncome', 'Monthly income');
  static String get weeklyPaycheck => _t('weeklyPaycheck', 'Weekly paycheck');
  static String get biweeklyPaycheck =>
      _t('biweeklyPaycheck', 'Paycheck every 2 weeks');
  static String get yearlySalary => _t('yearlySalary', 'Yearly salary');
  static String get daily => _t('daily', 'Daily');
  static String get every3Months => _t('every3Months', 'Every 3 months');
  static String get yearly => _t('yearly', 'Yearly');
  static String get dayShort => _t('dayShort', 'day');
  static String get wkShort => _t('wkShort', 'wk');
  static String get moShort => _t('moShort', 'mo');
  static String get qtrShort => _t('qtrShort', 'qtr');
  static String get yrShort => _t('yrShort', 'yr');

  // ---- Budget ----
  static String perMonthOf(String name) =>
      _f('perMonthOf', '{name} · per month', {'name': name});
  static String get addAnAmount => _t('addAnAmount', 'Add an amount');
  static String get savedToMyBudget =>
      _t('savedToMyBudget', 'Saved to a "My budget" folder');
  static String yourBalanceOf(String amount) =>
      _f('yourBalanceOf', 'your {amount} balance', {'amount': amount});
  static String amountPerMonthSlash(String amount) =>
      _f('amountPerMonthSlash', '{amount} / month', {'amount': amount});
  static String get budgetVsGuide =>
      _t('budgetVsGuide', 'Your budget next to the guide');
  static String whereCouldGo(String basis) =>
      _f('whereCouldGo', 'Where {basis} could go', {'basis': basis});
  static String get budgetDisclaimer => _t(
    'budgetDisclaimer',
    'These are estimates based on typical U.S. household spending, not financial advice. Rent, location and debt change a lot from person to person, so treat this as a starting point and adjust it to fit you.',
  );
  static String get household => _t('household', 'Household');
  static String get person => _t('person', 'Person');
  static String get people => _t('people', 'People');
  static String get rightOnGuide => _t('rightOnGuide', 'Right on the guide');
  static String aheadBy(String amount) =>
      _f('aheadBy', 'Ahead by {amount}', {'amount': amount});
  static String shortBy(String amount) =>
      _f('shortBy', 'Short by {amount}', {'amount': amount});
  static String savingBy(String amount) =>
      _f('savingBy', 'Saving {amount}', {'amount': amount});
  static String overBy(String amount) =>
      _f('overBy', 'Over by {amount}', {'amount': amount});
  static String get nothingToCompare => _t(
    'nothingToCompare',
    'Nothing to compare yet. Build your budget with the guided tour and your amounts will show up here, category by category.',
  );
  static String categoriesFilled(int filled, int total) => _f(
    'categoriesFilled',
    '{filled} of {total} categories filled in',
    {'filled': '$filled', 'total': '$total'},
  );
  static String get needsWantsOnly => _t(
    'needsWantsOnly',
    'Needs and wants only; savings are compared separately below.',
  );
  static String guideAmount(String amount) =>
      _f('guideAmount', 'Guide {amount}', {'amount': amount});
  static String youAmount(String amount) =>
      _f('youAmount', 'You {amount}', {'amount': amount});
  static String get notInBudget => _t('notInBudget', 'Not in your budget');

  // ---- Budget categories ----
  static String get catHousing => _t('catHousing', 'Housing');
  static String get catHousingEx => _t(
    'catHousingEx',
    'Rent or mortgage, property tax, home or renters insurance',
  );
  static String get catUtilities => _t('catUtilities', 'Utilities');
  static String get catUtilitiesEx =>
      _t('catUtilitiesEx', 'Electricity, natural gas, water, trash');
  static String get catPhone => _t('catPhone', 'Phone');
  static String get catPhoneEx => _t('catPhoneEx', 'Cell phone plan');
  static String get catInternet => _t('catInternet', 'Internet');
  static String get catInternetEx => _t('catInternetEx', 'Home internet');
  static String get catGroceries => _t('catGroceries', 'Groceries');
  static String get catGroceriesEx =>
      _t('catGroceriesEx', 'Food and drinks to cook at home');
  static String get catTransportation =>
      _t('catTransportation', 'Transportation');
  static String get catTransportationEx => _t(
    'catTransportationEx',
    'Car payment, gas, car insurance, upkeep, transit',
  );
  static String get catHealthCare => _t('catHealthCare', 'Health care');
  static String get catHealthCareEx =>
      _t('catHealthCareEx', 'Insurance premiums, copays, prescriptions');
  static String get catToiletries => _t('catToiletries', 'Toiletries');
  static String get catToiletriesEx =>
      _t('catToiletriesEx', 'Toothpaste, soap, shampoo, deodorant');
  static String get catPersonalCare => _t('catPersonalCare', 'Personal care');
  static String get catPersonalCareEx =>
      _t('catPersonalCareEx', 'Haircuts, skin care, grooming');
  static String get catHouseholdSupplies =>
      _t('catHouseholdSupplies', 'Household supplies');
  static String get catHouseholdSuppliesEx => _t(
    'catHouseholdSuppliesEx',
    'Toilet paper, paper towels, cleaning supplies, laundry detergent',
  );
  static String get catClothing => _t('catClothing', 'Clothing');
  static String get catClothingEx =>
      _t('catClothingEx', 'Clothes, shoes, seasonal items');
  static String get catDiningOut => _t('catDiningOut', 'Dining out');
  static String get catDiningOutEx =>
      _t('catDiningOutEx', 'Restaurants, takeout, coffee');
  static String get catEntertainment => _t('catEntertainment', 'Entertainment');
  static String get catEntertainmentEx =>
      _t('catEntertainmentEx', 'Streaming, hobbies, outings');
  static String get catGiftsDonations =>
      _t('catGiftsDonations', 'Gifts & donations');
  static String get catGiftsDonationsEx =>
      _t('catGiftsDonationsEx', 'Birthdays, holidays, charity');
  static String get catMiscellaneous => _t('catMiscellaneous', 'Miscellaneous');
  static String get catMiscellaneousEx =>
      _t('catMiscellaneousEx', 'Small unexpected costs, travel');
  static String get catEmergencyFund =>
      _t('catEmergencyFund', 'Emergency fund');
  static String get catEmergencyFundEx =>
      _t('catEmergencyFundEx', 'Aim for 3–6 months of expenses');
  static String get catSavings => _t('catSavings', 'Savings');
  static String get catSavingsEx =>
      _t('catSavingsEx', 'Goals like a car, a trip or a home');
  static String get catRetirement => _t('catRetirement', 'Retirement');
  static String get catRetirementEx => _t('catRetirementEx', '401(k), IRA');
  static String get catExtraDebtPayments =>
      _t('catExtraDebtPayments', 'Extra debt payments');
  static String get catExtraDebtPaymentsEx =>
      _t('catExtraDebtPaymentsEx', 'Credit cards and loans, above the minimum');
  static String get groupNeeds => _t('groupNeeds', 'Needs');
  static String get groupNeedsBlurb =>
      _t('groupNeedsBlurb', 'Bills and necessities');
  static String get groupWants => _t('groupWants', 'Wants');
  static String get groupWantsBlurb =>
      _t('groupWantsBlurb', 'Nice to have, easy to trim');
  static String get groupSavings => _t('groupSavings', 'Savings & debt');
  static String get groupSavingsBlurb =>
      _t('groupSavingsBlurb', 'Paying your future self');

  // ---- Tour ----
  static String get tourHousingRentRent => _t('tourHousingRentRent', 'Rent');
  static String get tourHousingRentRentInfo =>
      _t('tourHousingRentRentInfo', 'What you pay your landlord each month.');
  static String get tourHousingRentInsurance =>
      _t('tourHousingRentInsurance', 'Renters insurance');
  static String get tourHousingRentInsuranceInfo => _t(
    'tourHousingRentInsuranceInfo',
    'Covers your belongings if they are stolen or damaged. Often about \$10–\$25 a month. Leave blank if you don\'t have it.',
  );
  static String get tourHousingOwnMortgage =>
      _t('tourHousingOwnMortgage', 'Mortgage payment');
  static String get tourHousingOwnMortgageInfo => _t(
    'tourHousingOwnMortgageInfo',
    'Your monthly home loan payment. If your property tax and insurance are already included in it, leave those boxes blank.',
  );
  static String get tourHousingOwnTax =>
      _t('tourHousingOwnTax', 'Property tax');
  static String get tourHousingOwnTaxInfo => _t(
    'tourHousingOwnTaxInfo',
    'The tax your city or county charges on your home. Enter what you pay in a whole year and we\'ll work out the monthly amount for you.',
  );
  static String get tourHousingOwnInsurance =>
      _t('tourHousingOwnInsurance', 'Homeowners insurance');
  static String get tourHousingOwnInsuranceInfo => _t(
    'tourHousingOwnInsuranceInfo',
    'Protects your home and what\'s in it. Enter the monthly cost.',
  );
  static String get tourHousingOwnHoa => _t('tourHousingOwnHoa', 'HOA fees');
  static String get tourHousingOwnHoaInfo => _t(
    'tourHousingOwnHoaInfo',
    'Dues for a homeowners association, if your neighborhood or building has one.',
  );
  static String get tourHousingOwnMaintenance =>
      _t('tourHousingOwnMaintenance', 'Home maintenance');
  static String get tourHousingOwnMaintenanceInfo => _t(
    'tourHousingOwnMaintenanceInfo',
    'Money set aside for repairs and upkeep. A common rule of thumb is about 1% of the home\'s value per year.',
  );
  static String get tourHousingUtilElectricity =>
      _t('tourHousingUtilElectricity', 'Electricity');
  static String get tourHousingUtilElectricityInfo => _t(
    'tourHousingUtilElectricityInfo',
    'Your electric bill. If it changes through the year, use an average month.',
  );
  static String get tourHousingUtilGas =>
      _t('tourHousingUtilGas', 'Natural gas');
  static String get tourHousingUtilGasInfo => _t(
    'tourHousingUtilGasInfo',
    'Gas for heating, hot water or cooking, if your home uses it.',
  );
  static String get tourHousingUtilWater =>
      _t('tourHousingUtilWater', 'Water & sewer');
  static String get tourHousingUtilWaterInfo => _t(
    'tourHousingUtilWaterInfo',
    'Your water bill. Some places bill every 2 or 3 months, so divide it down to one month.',
  );
  static String get tourHousingUtilTrash =>
      _t('tourHousingUtilTrash', 'Trash & recycling');
  static String get tourHousingUtilTrashInfo => _t(
    'tourHousingUtilTrashInfo',
    'Garbage pickup, if you pay for it separately.',
  );
  static String get tourNeedsGroceries => _t('tourNeedsGroceries', 'Groceries');
  static String get tourNeedsGroceriesInfo =>
      _t('tourNeedsGroceriesInfo', 'Food and drinks you buy to make at home.');
  static String get tourNeedsPhone => _t('tourNeedsPhone', 'Phone');
  static String get tourNeedsPhoneInfo =>
      _t('tourNeedsPhoneInfo', 'Your cell phone plan.');
  static String get tourNeedsInternet => _t('tourNeedsInternet', 'Internet');
  static String get tourNeedsInternetInfo =>
      _t('tourNeedsInternetInfo', 'Home internet / Wi-Fi.');
  static String get tourNeedsToiletries =>
      _t('tourNeedsToiletries', 'Toiletries');
  static String get tourNeedsToiletriesInfo => _t(
    'tourNeedsToiletriesInfo',
    'Toothpaste, soap, shampoo, deodorant and similar.',
  );
  static String get tourNeedsPersonal =>
      _t('tourNeedsPersonal', 'Personal care');
  static String get tourNeedsPersonalInfo =>
      _t('tourNeedsPersonalInfo', 'Haircuts, skin care and grooming.');
  static String get tourNeedsHousehold =>
      _t('tourNeedsHousehold', 'Household supplies');
  static String get tourNeedsHouseholdInfo => _t(
    'tourNeedsHouseholdInfo',
    'Toilet paper, paper towels, cleaning supplies, laundry detergent.',
  );
  static String get tourNeedsClothing => _t('tourNeedsClothing', 'Clothing');
  static String get tourNeedsClothingInfo => _t(
    'tourNeedsClothingInfo',
    'Clothes and shoes, averaged out to a month.',
  );
  static String get tourNeedsHealth =>
      _t('tourNeedsHealth', 'Health insurance');
  static String get tourNeedsHealthInfo => _t(
    'tourNeedsHealthInfo',
    'What you pay for health insurance each month (if it comes out of your paycheck, you can leave this blank).',
  );
  static String get tourNeedsMedical =>
      _t('tourNeedsMedical', 'Medical & prescriptions');
  static String get tourNeedsMedicalInfo => _t(
    'tourNeedsMedicalInfo',
    'Copays, medicine and other medical costs in a typical month.',
  );
  static String get tourNeedsChildcare => _t('tourNeedsChildcare', 'Childcare');
  static String get tourNeedsChildcareInfo => _t(
    'tourNeedsChildcareInfo',
    'Daycare, babysitters or after-school care, if you have them.',
  );
  static String get tourTransportCarPayment =>
      _t('tourTransportCarPayment', 'Car payment');
  static String get tourTransportCarPaymentInfo => _t(
    'tourTransportCarPaymentInfo',
    'Your monthly car loan or lease payment.',
  );
  static String get tourTransportCarInsurance =>
      _t('tourTransportCarInsurance', 'Car insurance');
  static String get tourTransportCarInsuranceInfo => _t(
    'tourTransportCarInsuranceInfo',
    'If you pay every 6 months, divide that amount by 6.',
  );
  static String get tourTransportCarGas =>
      _t('tourTransportCarGas', 'Gas or charging');
  static String get tourTransportCarGasInfo => _t(
    'tourTransportCarGasInfo',
    'Fuel (or charging an electric car) in a typical month.',
  );
  static String get tourTransportCarTolls =>
      _t('tourTransportCarTolls', 'Tolls');
  static String get tourTransportCarTollsInfo => _t(
    'tourTransportCarTollsInfo',
    'Toll roads and bridges you use regularly.',
  );
  static String get tourTransportCarMaintenance =>
      _t('tourTransportCarMaintenance', 'Maintenance & repairs');
  static String get tourTransportCarMaintenanceInfo => _t(
    'tourTransportCarMaintenanceInfo',
    'Oil changes, tires and repairs. Setting a little aside each month helps when something breaks.',
  );
  static String get tourTransportCarParking =>
      _t('tourTransportCarParking', 'Parking');
  static String get tourTransportCarParkingInfo =>
      _t('tourTransportCarParkingInfo', 'Parking at home, work or downtown.');
  static String get tourTransportCarRegistration =>
      _t('tourTransportCarRegistration', 'Registration');
  static String get tourTransportCarRegistrationInfo => _t(
    'tourTransportCarRegistrationInfo',
    'Your yearly car registration or tags. Enter the yearly amount.',
  );
  static String get tourTransportCommuteTransit =>
      _t('tourTransportCommuteTransit', 'Transit pass');
  static String get tourTransportCommuteTransitInfo => _t(
    'tourTransportCommuteTransitInfo',
    'Bus, train or subway fares or a monthly pass.',
  );
  static String get tourTransportCommuteRideshare =>
      _t('tourTransportCommuteRideshare', 'Rideshare & taxis');
  static String get tourTransportCommuteRideshareInfo => _t(
    'tourTransportCommuteRideshareInfo',
    'Uber, Lyft or taxis in a typical month.',
  );
  static String get tourTransportCommuteBike =>
      _t('tourTransportCommuteBike', 'Bike or scooter');
  static String get tourTransportCommuteBikeInfo => _t(
    'tourTransportCommuteBikeInfo',
    'Bike-share or scooter rentals and upkeep.',
  );
  static String get tourWantsDining => _t('tourWantsDining', 'Dining out');
  static String get tourWantsDiningInfo =>
      _t('tourWantsDiningInfo', 'Restaurants, takeout, delivery and coffee.');
  static String get tourWantsHobbies => _t('tourWantsHobbies', 'Hobbies');
  static String get tourWantsHobbiesInfo => _t(
    'tourWantsHobbiesInfo',
    'Sports, crafts, games and other things you do for fun.',
  );
  static String get tourWantsGifts => _t('tourWantsGifts', 'Gifts & donations');
  static String get tourWantsGiftsInfo => _t(
    'tourWantsGiftsInfo',
    'Birthdays, holidays and giving to charity, averaged to a month.',
  );
  static String get tourWantsTravel => _t('tourWantsTravel', 'Travel');
  static String get tourWantsTravelInfo => _t(
    'tourWantsTravelInfo',
    'Trips and vacations. Divide a yearly travel budget by 12.',
  );
  static String get tourDebtStudent => _t('tourDebtStudent', 'Student loans');
  static String get tourDebtStudentInfo =>
      _t('tourDebtStudentInfo', 'Your monthly student loan payment.');
  static String get tourDebtExtra => _t('tourDebtExtra', 'Extra debt payments');
  static String get tourDebtExtraInfo => _t(
    'tourDebtExtraInfo',
    'Anything you pay on top of the minimums to clear debt faster.',
  );
  static String get tourSavingsEmergency =>
      _t('tourSavingsEmergency', 'Emergency fund');
  static String get tourSavingsEmergencyInfo => _t(
    'tourSavingsEmergencyInfo',
    'Money for surprises like a job loss or a big repair. A common goal is 3 to 6 months of expenses.',
  );
  static String get tourSavingsGeneral => _t('tourSavingsGeneral', 'Savings');
  static String get tourSavingsGeneralInfo => _t(
    'tourSavingsGeneralInfo',
    'Saving for goals like a car, a trip or a home.',
  );
  static String get tourSavingsRetirement =>
      _t('tourSavingsRetirement', 'Retirement');
  static String get tourSavingsRetirementInfo => _t(
    'tourSavingsRetirementInfo',
    'A 401(k), IRA or other retirement savings you pay into yourself.',
  );
  static String get stepComfortTitle =>
      _t('stepComfortTitle', 'Make it comfortable');
  static String get stepComfortSubtitle => _t(
    'stepComfortSubtitle',
    'Pick a text size and look that are easy for you to read.',
  );
  static String get stepComfortShort => _t('stepComfortShort', 'Comfort');
  static String get stepIncomeTitle => _t('stepIncomeTitle', 'Your income');
  static String get stepIncomeSubtitle => _t(
    'stepIncomeSubtitle',
    'So we can show what\'s left after your budget.',
  );
  static String get stepIncomeShort => _t('stepIncomeShort', 'Income');
  static String get stepHousingTitle => _t('stepHousingTitle', 'Housing');
  static String get stepHousingSubtitle => _t(
    'stepHousingSubtitle',
    'Where you live and the bills that come with it.',
  );
  static String get stepHousingShort => _t('stepHousingShort', 'Housing');
  static String get stepNeedsTitle => _t('stepNeedsTitle', 'Everyday needs');
  static String get stepNeedsSubtitle =>
      _t('stepNeedsSubtitle', 'The regular things every household buys.');
  static String get stepNeedsShort => _t('stepNeedsShort', 'Needs');
  static String get stepTransportTitle =>
      _t('stepTransportTitle', 'Getting around');
  static String get stepTransportSubtitle =>
      _t('stepTransportSubtitle', 'Car costs, transit and rides.');
  static String get stepTransportShort =>
      _t('stepTransportShort', 'Transportation');
  static String get stepWantsTitle => _t('stepWantsTitle', 'Wants');
  static String get stepWantsSubtitle =>
      _t('stepWantsSubtitle', 'Fun and extras: nice to have, easy to trim.');
  static String get stepWantsShort => _t('stepWantsShort', 'Wants');
  static String get stepSavingsTitle =>
      _t('stepSavingsTitle', 'Savings & debt');
  static String get stepSavingsSubtitle => _t(
    'stepSavingsSubtitle',
    'Paying your future self, and paying down debt.',
  );
  static String get stepSavingsShort =>
      _t('stepSavingsShort', 'Savings & debt');
  static String get stepDoneTitle => _t('stepDoneTitle', 'All set!');
  static String get stepDoneSubtitle => _t(
    'stepDoneSubtitle',
    'Here\'s your budget. You can change any item later.',
  );
  static String get stepDoneShort => _t('stepDoneShort', 'Finish');
  static String get editBudgetQ => _t('editBudgetQ', 'Edit your budget?');
  static String get editBudgetBody => _t(
    'editBudgetBody',
    'This walks you through each part of your budget again, with your current amounts already filled in.\n\nJust need to change one or two things? Close this and tap any item in your Budget folders to edit it on its own.',
  );
  static String get notNow => _t('notNow', 'Not now');
  static String get startTour => _t('startTour', 'Start the tour');
  static String get folderHousing => _t('folderHousing', 'Housing');
  static String get folderNeeds => _t('folderNeeds', 'Everyday needs');
  static String get folderTransport => _t('folderTransport', 'Transportation');
  static String get folderWants => _t('folderWants', 'Wants');
  static String get folderDebt => _t('folderDebt', 'Debt');
  static String get folderSavingsPlan =>
      _t('folderSavingsPlan', 'Savings plan');
  static String get leaveTourQ => _t('leaveTourQ', 'Leave the tour?');
  static String get leaveTourBody => _t(
    'leaveTourBody',
    'Steps you finished are already saved. You can come back anytime with Edit Budget.',
  );
  static String get keepGoing => _t('keepGoing', 'Keep going');
  static String get leave => _t('leave', 'Leave');
  static String get leaveTour => _t('leaveTour', 'Leave the tour');
  static String get budgetTour => _t('budgetTour', 'Budget tour');
  static String get finish => _t('finish', 'Finish');
  static String nextStep(String name) =>
      _f('nextStep', 'Next: {name}', {'name': name});
  static String get back => _t('back', 'Back');
  static String get skipStep => _t('skipStep', 'Skip this step');
  static String get changeInAccessibility => _t(
    'changeInAccessibility',
    'You can change these later in Settings → Accessibility.',
  );
  static String get howPaid => _t('howPaid', 'How do you get paid?');
  static String get moneyRightNow =>
      _t('moneyRightNow', 'Money you have right now');
  static String get rentOrOwn =>
      _t('rentOrOwn', 'Do you rent or own your home?');
  static String get iRent => _t('iRent', 'I rent');
  static String get iOwn => _t('iOwn', 'I own');
  static String get yourHome => _t('yourHome', 'Your home');
  static String get yourRental => _t('yourRental', 'Your rental');
  static String get utilities => _t('utilities', 'Utilities');
  static String get otherHousing => _t('otherHousing', 'Other housing costs');
  static String get other => _t('other', 'Other');
  static String get otherNeeds => _t('otherNeeds', 'Other needs');
  static String get getAround => _t('getAround', 'How do you get around?');
  static String get ownVehicle => _t('ownVehicle', 'I own or lease a vehicle');
  static String get useTransit =>
      _t('useTransit', 'I use transit or rideshare');
  static String get yourVehicle => _t('yourVehicle', 'Your vehicle');
  static String get commuting => _t('commuting', 'Commuting');
  static String get otherTransport =>
      _t('otherTransport', 'Other transportation');
  static String get entertainment => _t('entertainment', 'Entertainment');
  static String get addEntertainment =>
      _t('addEntertainment', 'Add entertainment');
  static String get entertainmentHint =>
      _t('entertainmentHint', 'Movies, concerts, games, outings...');
  static String get egMovies => _t('egMovies', 'e.g. Movies');
  static String get addSubscription =>
      _t('addSubscription', 'Add a subscription');
  static String get subsHint => _t(
    'subsHint',
    'Streaming, music, apps... These go in your Subscriptions list.',
  );
  static String alreadyInSubs(String names) => _f(
    'alreadyInSubs',
    'Already in Subscriptions: {names}. Add any new ones here.',
    {'names': names},
  );
  static String get egNetflix => _t('egNetflix', 'e.g. Netflix');
  static String get otherWants => _t('otherWants', 'Other wants');
  static String get haveCreditCards =>
      _t('haveCreditCards', 'Do you have credit cards?');
  static String get no => _t('no', 'No');
  static String get yes => _t('yes', 'Yes');
  static String get yourCreditCards =>
      _t('yourCreditCards', 'Your credit cards');
  static String get addCard => _t('addCard', 'Add a card');
  static String get cardHint =>
      _t('cardHint', 'What you pay on each card in a month.');
  static String get egVisa => _t('egVisa', 'e.g. Visa');
  static String get otherDebt => _t('otherDebt', 'Other debt');
  static String get savingsGoInContainer =>
      _t('savingsGoInContainer', 'These go in your Savings container.');
  static String get yourBudgetFolders =>
      _t('yourBudgetFolders', 'Your Budget folders');
  static String get nothingAddedYet => _t(
    'nothingAddedYet',
    'Nothing added yet. You can run this tour again anytime with Edit Budget.',
  );
  static String itemsCount(int count) =>
      _f('itemsCount', '{count} items', {'count': '$count'});
  static String get totalPerMonth => _t('totalPerMonth', 'Total per month');
  static String get savingPerMonth => _t('savingPerMonth', 'Saving per month');
  static String get wantGuide =>
      _t('wantGuide', 'Want a guide to compare with?');
  static String get householdSizeQ => _t(
    'householdSizeQ',
    'How many people live in your household (including you)?',
  );
  static String get typeMonthly =>
      _t('typeMonthly', 'Type a monthly amount for what applies to you.');
  static String get leaveBlankNA =>
      _t('leaveBlankNA', 'Leave anything that doesn\'t apply blank.');
  static String get tapInfo =>
      _t('tapInfo', 'Tap ⓘ to see what an item means.');
  static String get perYrSuffix => _t('perYrSuffix', '/ yr');
  static String equalsAMonth(String amount) =>
      _f('equalsAMonth', '= {amount} a month', {'amount': amount});
  static String get savedSoFarShort => _t('savedSoFarShort', 'Saved so far');
  static String get remove => _t('remove', 'Remove');
  static String tourStepOf(int step, int total) => _f(
    'tourStepOf',
    'Step {step} of {total}',
    {'step': '$step', 'total': '$total'},
  );
  static String get tourShowEstimated =>
      _t('tourShowEstimated', 'Show the Estimated Budget');
  static String get tourShowEstimatedSub => _t(
    'tourShowEstimatedSub',
    'Adds a Budget tab that suggests how to split your income and compares it with what you entered.',
  );
  static String get compare => _t('compare', 'Compare');
  static String get edit => _t('edit', 'Edit');
  static String get youSpend => _t('youSpend', 'You spend');
  static String yearsCount(int years) =>
      _f('yearsCount', '{years} years', {'years': '$years'});
  static String monthsShort(int months) =>
      _f('monthsShort', '{months} mo', {'months': '$months'});
  static String get days => _t('days', 'days');
  static String get errNotBackup =>
      _t('errNotBackup', 'This file isn\'t an ExpencyView backup.');
  static String get errNewerApp => _t(
    'errNewerApp',
    'This backup is from a newer version of ExpencyView. Update the app, then try again.',
  );
  static String get errWrongPass => _t(
    'errWrongPass',
    'Wrong passphrase, or the file was changed. Check the passphrase and try again.',
  );
  static String get errCorrupt =>
      _t('errCorrupt', 'This backup file is damaged and can\'t be read.');
  static String errWeakPass(int min) => _f(
    'errWeakPass',
    'Use a passphrase of at least {min} characters.',
    {'min': '$min'},
  );
  static String errNewerData(int format) => _f(
    'errNewerData',
    'This data is from a newer version of ExpencyView (format {format}). Update the app to open it.',
    {'format': '$format'},
  );
  static String get errUnreadable => _t(
    'errUnreadable',
    'Your saved data could not be read, so nothing was changed. Restore a backup to continue.',
  );
  static String get applyChanges => _t('applyChanges', 'Apply changes');
  static String versionWithNote(String version, String note) => _f(
    'versionWithNote',
    'Version {version} · {note}',
    {'version': version, 'note': note},
  );

  // ---- Modes & welcome ----
  static String get welcomeHowUse =>
      _t('welcomeHowUse', 'How will you use ExpencyView?');
  static String get welcomePickIntro => _t(
    'welcomePickIntro',
    'Pick one to start a short guided setup. You can change it anytime in Settings.',
  );
  static String get modePersonal => _t('modePersonal', 'Personal');
  static String get modePersonalText => _t(
    'modePersonalText',
    'Track your own income, bills, subscriptions and savings. Business tools stay hidden.',
  );
  static String get modeBusiness => _t('modeBusiness', 'Business');
  static String get modeBusinessText => _t(
    'modeBusinessText',
    'Track your small business: money in, money out, profit and customers. Business becomes your home screen and personal budgeting stays hidden.',
  );
  static String get modeBoth => _t('modeBoth', 'Both');
  static String get modeBothText => _t(
    'modeBothText',
    'Keep your personal budget and your business side by side, each on its own screen.',
  );
  static String get modePersonalShort =>
      _t('modePersonalShort', 'Your own money only');
  static String get modeBusinessShort =>
      _t('modeBusinessShort', 'Your business only');
  static String get modeBothShort =>
      _t('modeBothShort', 'Personal and business');
  static String get tryDemoLink =>
      _t('tryDemoLink', 'Not ready to put your info in? Try a demo');
  static String get language => _t('language', 'Language');
  static String get howYouUse => _t('howYouUse', 'How you use ExpencyView');
  static String get bothViewTitle =>
      _t('bothViewTitle', 'Personal and business money');
  static String get bothSeparate => _t('bothSeparate', 'Keep separate');
  static String get bothSeparateSub => _t(
    'bothSeparateSub',
    'Personal and business totals are never added together',
  );
  static String get bothMerged =>
      _t('bothMerged', 'Pay yourself from the business');
  static String get bothMergedSub => _t(
    'bothMergedSub',
    'Adds a share of business profit to your personal income',
  );
  static String ownerShare(int pct) => _f(
    'ownerShare',
    'Share of profit you pay yourself: {pct}%',
    {'pct': '$pct'},
  );
  static String payFromBusiness(String amount) => _f(
    'payFromBusiness',
    'Includes {amount} pay from your business',
    {'amount': amount},
  );
  static String get businessSetup => _t('businessSetup', 'Business setup');
  static String get businessSetupSub =>
      _t('businessSetupSub', 'Walk through your business numbers step by step');
  static String get tabBusiness => _t('tabBusiness', 'Business');
  static String get tabCompare => _t('tabCompare', 'Compare');
  static String get translationNote =>
      _t('translationNote', 'Translations may be wrong.');
  static String get reportTranslation =>
      _t('reportTranslation', 'Report a mistake');

  // ---- Business home ----
  static String get yourBusiness => _t('yourBusiness', 'Your business');
  static String get bizRevenue => _t('bizRevenue', 'Money in');
  static String get bizCosts => _t('bizCosts', 'Money out');
  static String get bizProfit => _t('bizProfit', 'Profit');
  static String get bizLoss => _t('bizLoss', 'Loss');
  static String get periodWeek => _t('periodWeek', 'Week');
  static String get periodMonth => _t('periodMonth', 'Month');
  static String get periodQuarter => _t('periodQuarter', 'Quarter');
  static String get periodYear => _t('periodYear', 'Year');
  static String get perWeekLower => _t('perWeekLower', 'per week');
  static String get perMonthLower => _t('perMonthLower', 'per month');
  static String get perQuarterLower => _t('perQuarterLower', 'per quarter');
  static String get perYearLower => _t('perYearLower', 'per year');
  static String get bizPeriodNote => _t(
    'bizPeriodNote',
    'Estimates from your monthly figures (a month = 4 weeks).',
  );
  static String marginLabel(int pct) =>
      _f('marginLabel', 'Profit margin {pct}%', {'pct': '$pct'});
  static String get costToRevenue =>
      _t('costToRevenue', 'Cost-to-revenue ratio');
  static String costToRevenueText(int pct) => _f(
    'costToRevenueText',
    'For every \$100 you bring in, about \${pct} goes to costs.',
    {'pct': '$pct'},
  );
  static String get costToRevenueOver =>
      _t('costToRevenueOver', 'Costs are higher than revenue right now.');
  static String get costToRevenueNone =>
      _t('costToRevenueNone', 'Add money in to see this.');
  static String get addRevenue => _t('addRevenue', 'Add money in');
  static String get revenueEmpty =>
      _t('revenueEmpty', 'Add what you sell or earn, like sales or services.');
  static String get addCost => _t('addCost', 'Add a cost');
  static String get costsEmpty =>
      _t('costsEmpty', 'Add rent, supplies, fees, ads and other costs.');
  static String get costType => _t('costType', 'Cost type');
  static String get fixedCost => _t('fixedCost', 'Fixed');
  static String get variableCost => _t('variableCost', 'Variable');
  static String get costTypeHelp => _t(
    'costTypeHelp',
    'Fixed costs stay the same each month (rent). Variable costs grow with sales (ingredients, card fees).',
  );
  static String get editRevenue => _t('editRevenue', 'Edit money in');
  static String get editCost => _t('editCost', 'Edit cost');
  static String get bizName => _t('bizName', 'Business name');
  static String get customersTitle =>
      _t('customersTitle', 'Customers & commissions');
  static String thisMonthLabel(String month) =>
      _f('thisMonthLabel', 'This month ({month})', {'month': month});
  static String get customers => _t('customers', 'Customers');
  static String get commissionSales =>
      _t('commissionSales', 'Commissioned sales');
  static String get commissionTotal =>
      _t('commissionTotal', 'Total commission paid');
  static String get updateThisMonth =>
      _t('updateThisMonth', 'Update this month');
  static String get countsEmpty =>
      _t('countsEmpty', 'Add how many customers you had this month.');
  static String customersVsLast(String change) => _f(
    'customersVsLast',
    '{change} customers vs the month before',
    {'change': change},
  );
  static String breakEven(int count) => _f(
    'breakEven',
    'About {count} customers a month cover your fixed costs.',
    {'count': '$count'},
  );
  static String get breakEvenNone => _t(
    'breakEvenNone',
    'Add customers, money in and costs to see your break-even point.',
  );
  static String perCustomer(String amount) => _f(
    'perCustomer',
    'Each customer brings in about {amount}',
    {'amount': amount},
  );
  static String avgCommission(String amount) =>
      _f('avgCommission', 'Average commission: {amount}', {'amount': amount});
  static String get estimatorTitle =>
      _t('estimatorTitle', 'What if? Customer estimator');
  static String get estCustomers => _t('estCustomers', 'Customers in a month');
  static String get estCommissions =>
      _t('estCommissions', 'Commissioned sales in a month');
  static String get estNote => _t(
    'estNote',
    'A rough estimate using your own averages. Real months will differ.',
  );
  static String get estNeedsData => _t(
    'estNeedsData',
    'Add this month\'s customers and your money in to use the estimator.',
  );
  static String get pricesTitle => _t('pricesTitle', 'Prices');
  static String get addProduct => _t('addProduct', 'Add a product or service');
  static String get productsEmpty =>
      _t('productsEmpty', 'Add what you sell to track how its price changes.');
  static String get productName => _t('productName', 'Product or service');
  static String get newPrice => _t('newPrice', 'New price (from today)');
  static String priceSince(String change, String date) => _f(
    'priceSince',
    '{change} since {date}',
    {'change': change, 'date': date},
  );
  static String get priceNoChange =>
      _t('priceNoChange', 'Add a new price later to see the change');
  static String priceWhatIf(String pct) =>
      _f('priceWhatIf', 'If all prices changed by {pct}%', {'pct': pct});
  static String priceWhatIfResult(String amount, String change) => _f(
    'priceWhatIfResult',
    'Money in about {amount} a month ({change})',
    {'amount': amount, 'change': change},
  );
  static String get priceWhatIfNote => _t(
    'priceWhatIfNote',
    'Assumes customers buy the same amount. Real customers may react to a price change.',
  );
  static String get bizEstimateNote => _t(
    'bizEstimateNote',
    'All business figures are estimates from what you enter, not accounting or tax advice.',
  );

  // ---- Compare ----
  static String get compareTitle => _t('compareTitle', 'Compare options');
  static String get compareIntro => _t(
    'compareIntro',
    'Weigh suppliers and marketing ideas side by side: cost, pros and cons.',
  );
  static String get groupSupplies => _t('groupSupplies', 'Supplies');
  static String get groupMarketing => _t('groupMarketing', 'Marketing');
  static String get addOption => _t('addOption', 'Add an option');
  static String get editOption => _t('editOption', 'Edit option');
  static String get optionName => _t('optionName', 'Option name');
  static String get cost => _t('cost', 'Cost');
  static String get prosHint => _t('prosHint', 'Pros (one per line)');
  static String get consHint => _t('consHint', 'Cons (one per line)');
  static String get pros => _t('pros', 'Pros');
  static String get cons => _t('cons', 'Cons');
  static String get lowestCost => _t('lowestCost', 'Lowest cost');
  static String moreThanLowest(String amount) => _f(
    'moreThanLowest',
    '{amount} a month more than the lowest',
    {'amount': amount},
  );
  static String get compareEmpty =>
      _t('compareEmpty', 'Add two or more options to compare them.');
  static String monthAndYear(String month, String year) => _f(
    'monthAndYear',
    '{month} a month · {year} a year',
    {'month': month, 'year': year},
  );
  static String get compareNote => _t(
    'compareNote',
    'Costs are your own estimates. Check current prices before you decide.',
  );

  // ---- Business tour ----
  static String get bizTourNameText => _t(
    'bizTourNameText',
    'What is your business called? This is only shown to you.',
  );
  static String get bizTourInText => _t(
    'bizTourInText',
    'What you sell or earn, and how often. Rough numbers are fine.',
  );
  static String get bizTourOutText => _t(
    'bizTourOutText',
    'Rent, supplies, fees, ads, software, pay. Mark costs that grow with sales as Variable.',
  );
  static String get bizTourCustText => _t(
    'bizTourCustText',
    'How many customers you had this month. This powers the break-even point and the estimator.',
  );
  static String get bizTourDone =>
      _t('bizTourDone', 'All set! Here is your business at a glance.');

  // ---- Demo ----
  static String get demoIntroTitle =>
      _t('demoIntroTitle', 'Try ExpencyView with sample data');
  static String get demoBenefit1 => _t(
    'demoBenefit1',
    'See every screen filled in before you add anything of your own.',
  );
  static String get demoBenefit2 => _t(
    'demoBenefit2',
    'Tap, edit and explore freely. Changes are thrown away when you leave.',
  );
  static String get demoBenefit3 => _t(
    'demoBenefit3',
    'Your real information is never opened, changed or sent anywhere.',
  );
  static String get demoStart => _t('demoStart', 'Start the demo');
  static String get demoBanner => _t('demoBanner', 'Demo Mode');
  static String get demoBannerSub =>
      _t('demoBannerSub', 'Sample data, nothing is saved');
  static String get exitDemo => _t('exitDemo', 'Exit demo');
  static String get offInDemo => _t('offInDemo', 'Not available in demo mode.');
  static String get demoPointTotals => _t(
    'demoPointTotals',
    'Your totals: money in, spending and what is left.',
  );
  static String get demoPointAdd =>
      _t('demoPointAdd', 'Add bills, subscriptions and savings here.');
  static String get demoPointTabs =>
      _t('demoPointTabs', 'Tap these buttons, or swipe, to switch screens.');
  static String get demoPointMenu => _t(
    'demoPointMenu',
    'More screens are here, like your budget, chart and tips.',
  );
  static String get demoPointSettings => _t(
    'demoPointSettings',
    'Settings: language, look, and how you use the app.',
  );
  static String get demoPointBiz =>
      _t('demoPointBiz', 'Your business: profit, trends and estimates.');
  static String get demoPointExit => _t(
    'demoPointExit',
    'Leave the demo anytime. Your own data is waiting, untouched.',
  );
  static String get demoBills => _t('demoBills', 'Bills');
  static String get demoRent => _t('demoRent', 'Rent');
  static String get demoInternet => _t('demoInternet', 'Internet');
  static String get demoPhone => _t('demoPhone', 'Phone');
  static String get demoStreaming => _t('demoStreaming', 'Streaming');
  static String get demoEmergency => _t('demoEmergency', 'Emergency fund');
  static String get demoBizName => _t('demoBizName', 'Sample Bakery');
  static String get demoBizBread => _t('demoBizBread', 'Bread & pastries');
  static String get demoBizCatering => _t('demoBizCatering', 'Catering');
  static String get demoBizRent => _t('demoBizRent', 'Shop rent');
  static String get demoBizInsurance => _t('demoBizInsurance', 'Insurance');
  static String get demoBizIngredients =>
      _t('demoBizIngredients', 'Ingredients');
  static String get demoBizCardFees => _t('demoBizCardFees', 'Card fees');
  static String get demoBizSourdough =>
      _t('demoBizSourdough', 'Sourdough loaf');
  static String get demoBizCroissant => _t('demoBizCroissant', 'Croissant');
  static String get demoOptFlourA => _t('demoOptFlourA', 'Flour: local mill');
  static String get demoOptFlourAPros =>
      _t('demoOptFlourAPros', 'Fresher flour\nDelivers twice a week');
  static String get demoOptFlourACons => _t('demoOptFlourACons', 'Costs more');
  static String get demoOptFlourB =>
      _t('demoOptFlourB', 'Flour: wholesale club');
  static String get demoOptFlourBPros =>
      _t('demoOptFlourBPros', 'Lower price\nOpen late');
  static String get demoOptFlourBCons =>
      _t('demoOptFlourBCons', 'Pick it up yourself\nBuy in bulk only');
  static String get demoOptFlyers => _t('demoOptFlyers', 'Flyers');
  static String get demoOptFlyersPros =>
      _t('demoOptFlyersPros', 'Reaches neighbors\nEasy to hand out');
  static String get demoOptFlyersCons =>
      _t('demoOptFlyersCons', 'Hard to track results');
  static String get demoOptSocialAds =>
      _t('demoOptSocialAds', 'Social media ads');
  static String get demoOptSocialAdsPros =>
      _t('demoOptSocialAdsPros', 'Can target nearby people\nCan stop anytime');
  static String get demoOptSocialAdsCons =>
      _t('demoOptSocialAdsCons', 'Takes time to learn\nCosts can add up');

  // ---- Share & review ----
  static String get shareApp => _t('shareApp', 'Share ExpencyView');
  static String get shareAppSub =>
      _t('shareAppSub', 'Send the link to a friend');
  static String get shareText => _t(
    'shareText',
    'A free, private budget tracker that runs in your browser.',
  );
  static String get linkCopied => _t('linkCopied', 'Link copied');
  static String get supportKofi => _t('supportKofi', 'Support on Ko-fi');
  static String get reviewTitle => _t('reviewTitle', 'Enjoying ExpencyView?');
  static String get reviewText =>
      _t('reviewText', 'A quick review helps make it better for everyone.');
  static String get reviewYes => _t('reviewYes', 'Leave a review');
  static String get reviewNo => _t('reviewNo', 'No thanks');
  static String get dismiss => _t('dismiss', 'Dismiss');

  // ---- Wide screen ----
  static String get glanceBizEmpty => _t(
    'glanceBizEmpty',
    'Add money in and money out to see your business at a glance.',
  );

  // ---- Business tour items ----
  static String get bizInStore => _t('bizInStore', 'Sales in store');
  static String get bizInStoreInfo => _t('bizInStoreInfo', 'Money from customers buying in person.');
  static String get bizInOnline => _t('bizInOnline', 'Online orders');
  static String get bizInOnlineInfo => _t('bizInOnlineInfo', 'Orders through a website, app or delivery service.');
  static String get bizInWholesale => _t('bizInWholesale', 'Wholesale & catering');
  static String get bizInWholesaleInfo => _t('bizInWholesaleInfo', 'Big orders for other businesses or events.');
  static String get bizInClients => _t('bizInClients', 'Client work');
  static String get bizInClientsInfo => _t('bizInClientsInfo', 'Money for jobs, visits or hours you bill.');
  static String get bizInRetainers => _t('bizInRetainers', 'Retainers & memberships');
  static String get bizInRetainersInfo => _t('bizInRetainersInfo', 'Clients who pay a set amount every month.');
  static String get bizInTips => _t('bizInTips', 'Tips');
  static String get bizInTipsInfo => _t('bizInTipsInfo', 'Tips from clients, on average in a month.');
  static String get bizInSales => _t('bizInSales', 'Product sales');
  static String get bizInSalesInfo => _t('bizInSalesInfo', 'Things you sell online, after refunds.');
  static String get bizInSubs => _t('bizInSubs', 'Subscribers & memberships');
  static String get bizInSubsInfo => _t('bizInSubsInfo', 'People who pay you every month.');
  static String get bizInAds => _t('bizInAds', 'Ads & sponsorships');
  static String get bizInAdsInfo => _t('bizInAdsInfo', 'Money from ads, sponsors or affiliate links.');
  static String get bizInCommission => _t('bizInCommission', 'Commissions earned');
  static String get bizInCommissionInfo => _t('bizInCommissionInfo', 'What you earn from sales or deals in a typical month.');
  static String get bizInBase => _t('bizInBase', 'Base pay or fees');
  static String get bizInBaseInfo => _t('bizInBaseInfo', 'Any set pay or fees you get each month.');
  static String get bizInBonus => _t('bizInBonus', 'Bonuses');
  static String get bizInBonusInfo => _t('bizInBonusInfo', 'Bonuses spread out to a month (divide a yearly bonus by 12).');
  static String get bizInServices => _t('bizInServices', 'Services');
  static String get bizInServicesInfo => _t('bizInServicesInfo', 'Money from work you do for others.');
  static String get bizFixedRent => _t('bizFixedRent', 'Rent or workspace');
  static String get bizFixedRentInfo => _t('bizFixedRentInfo', 'Shop, office, booth or storage rent.');
  static String get bizFixedUtilities => _t('bizFixedUtilities', 'Utilities');
  static String get bizFixedUtilitiesInfo => _t('bizFixedUtilitiesInfo', 'Power, water and gas for the business.');
  static String get bizFixedInsurance => _t('bizFixedInsurance', 'Business insurance');
  static String get bizFixedInsuranceInfo => _t('bizFixedInsuranceInfo', 'Liability or property insurance. Enter the monthly cost.');
  static String get bizFixedSoftware => _t('bizFixedSoftware', 'Software & subscriptions');
  static String get bizFixedSoftwareInfo => _t('bizFixedSoftwareInfo', 'Apps, website, point-of-sale and other tools.');
  static String get bizFixedPhone => _t('bizFixedPhone', 'Phone & internet');
  static String get bizFixedPhoneInfo => _t('bizFixedPhoneInfo', 'The share you use for the business.');
  static String get bizFixedLoan => _t('bizFixedLoan', 'Loan payments');
  static String get bizFixedLoanInfo => _t('bizFixedLoanInfo', 'Monthly payments on business loans or equipment.');
  static String get bizFixedPay => _t('bizFixedPay', 'Pay');
  static String get bizFixedPayInfo => _t('bizFixedPayInfo', 'Pay for staff, and any set pay you give yourself.');
  static String get bizFixedAccounting => _t('bizFixedAccounting', 'Bookkeeping & accounting');
  static String get bizFixedAccountingInfo => _t('bizFixedAccountingInfo', 'Bookkeeper, accountant or tax help, averaged to a month.');
  static String get bizFixedLicenses => _t('bizFixedLicenses', 'Licenses & permits');
  static String get bizFixedLicensesInfo => _t('bizFixedLicensesInfo', 'Business licenses, permits and memberships. Enter the yearly amount.');
  static String get bizVarStock => _t('bizVarStock', 'Stock & ingredients');
  static String get bizVarStockInfo => _t('bizVarStockInfo', 'What you buy to make or resell.');
  static String get bizVarPackaging => _t('bizVarPackaging', 'Packaging');
  static String get bizVarPackagingInfo => _t('bizVarPackagingInfo', 'Bags, boxes, labels and cups.');
  static String get bizVarCardFees => _t('bizVarCardFees', 'Card fees');
  static String get bizVarCardFeesInfo => _t('bizVarCardFeesInfo', 'Fees for card and app payments.');
  static String get bizVarDelivery => _t('bizVarDelivery', 'Delivery');
  static String get bizVarDeliveryInfo => _t('bizVarDeliveryInfo', 'Delivery apps or drivers.');
  static String get bizVarMarketing => _t('bizVarMarketing', 'Marketing & ads');
  static String get bizVarMarketingInfo => _t('bizVarMarketingInfo', 'Flyers, ads and promotions.');
  static String get bizVarSupplies => _t('bizVarSupplies', 'Supplies');
  static String get bizVarSuppliesInfo => _t('bizVarSuppliesInfo', 'Products and tools used up on jobs.');
  static String get bizVarTravel => _t('bizVarTravel', 'Travel & gas');
  static String get bizVarTravelInfo => _t('bizVarTravelInfo', 'Driving to clients, parking and tolls.');
  static String get bizVarContractors => _t('bizVarContractors', 'Contractors');
  static String get bizVarContractorsInfo => _t('bizVarContractorsInfo', 'Help you pay per job.');
  static String get bizVarShipping => _t('bizVarShipping', 'Shipping');
  static String get bizVarShippingInfo => _t('bizVarShippingInfo', 'Postage and shipping supplies.');
  static String get bizVarPlatform => _t('bizVarPlatform', 'Platform & payment fees');
  static String get bizVarPlatformInfo => _t('bizVarPlatformInfo', 'Marketplace, app store and payment fees.');
  static String get bizVarSplits => _t('bizVarSplits', 'Splits & fees');
  static String get bizVarSplitsInfo => _t('bizVarSplitsInfo', 'Broker or company splits and per-deal fees.');

  // ---- Business setup ----
  static String get bizTypeQ => _t('bizTypeQ', 'What kind of business is it?');
  static String get bizTypeShop => _t('bizTypeShop', 'Shop or food');
  static String get bizTypeShopSub => _t('bizTypeShopSub', 'Store, bakery, food truck, crafts');
  static String get bizTypeServices => _t('bizTypeServices', 'Services');
  static String get bizTypeServicesSub => _t('bizTypeServicesSub', 'Cleaning, salon, repairs, tutoring, freelance');
  static String get bizTypeOnline => _t('bizTypeOnline', 'Online');
  static String get bizTypeOnlineSub => _t('bizTypeOnlineSub', 'Online store, content, apps');
  static String get bizTypeSales => _t('bizTypeSales', 'Sales & commission');
  static String get bizTypeSalesSub => _t('bizTypeSalesSub', 'Real estate, insurance, direct sales');
  static String get bizTypeOther => _t('bizTypeOther', 'Something else');
  static String get bizTypeOtherSub => _t('bizTypeOtherSub', 'Start with a simple list');
  static String get bizStepAboutTitle => _t('bizStepAboutTitle', 'Your business');
  static String get bizStepAboutSubtitle => _t('bizStepAboutSubtitle', 'Its name and the kind of work it does.');
  static String get bizStepAboutShort => _t('bizStepAboutShort', 'About');
  static String get bizStepInTitle => _t('bizStepInTitle', 'Money in');
  static String get bizStepInSubtitle => _t('bizStepInSubtitle', 'What the business earns in a typical month.');
  static String get bizStepInShort => _t('bizStepInShort', 'Money in');
  static String get bizStepFixedTitle => _t('bizStepFixedTitle', 'Fixed costs');
  static String get bizStepFixedSubtitle => _t('bizStepFixedSubtitle', 'Costs that stay about the same every month.');
  static String get bizStepFixedShort => _t('bizStepFixedShort', 'Fixed costs');
  static String get bizStepVarTitle => _t('bizStepVarTitle', 'Variable costs');
  static String get bizStepVarSubtitle => _t('bizStepVarSubtitle', 'Costs that go up and down with your sales.');
  static String get bizStepVarShort => _t('bizStepVarShort', 'Variable costs');
  static String get bizStepCustTitle => _t('bizStepCustTitle', 'Customers');
  static String get bizStepCustSubtitle => _t('bizStepCustSubtitle', 'How many people bought, and commissions you pay.');
  static String get bizStepCustShort => _t('bizStepCustShort', 'Customers');
  static String get bizStepPricesTitle => _t('bizStepPricesTitle', 'Prices');
  static String get bizStepPricesSubtitle => _t('bizStepPricesSubtitle', 'What you charge, so you can see it change over time.');
  static String get bizStepPricesShort => _t('bizStepPricesShort', 'Prices');
  static String get bizStepDoneSubtitle => _t('bizStepDoneSubtitle', 'Here is your business. You can change anything later.');
  static String get backToChoices => _t('backToChoices', 'Back to the 3 choices');
  static String get otherMoneyIn => _t('otherMoneyIn', 'Other money in');
  static String get otherFixedCosts => _t('otherFixedCosts', 'Other fixed costs');
  static String get otherVarCosts => _t('otherVarCosts', 'Other variable costs');
  static String get egMoneyIn => _t('egMoneyIn', 'e.g. Gift cards');
  static String get egCost => _t('egCost', 'e.g. Cleaning');
  static String get egProduct => _t('egProduct', 'e.g. Haircut');
  static String get custShop => _t('custShop', 'Customers this month');
  static String get custServices => _t('custServices', 'Clients this month');
  static String get custOnline => _t('custOnline', 'Orders this month');
  static String get custSales => _t('custSales', 'Deals closed this month');
  static String get commissionsYouPay => _t('commissionsYouPay', 'Commissions you pay');
  static String get commissionsYouPayHint => _t('commissionsYouPayHint', 'Leave blank if you don\'t pay anyone a commission.');
  static String get commissionCount => _t('commissionCount', 'Sales with a commission');
  static String get pricesHint => _t('pricesHint', 'Add what you sell and what it costs today.');
  static String get bizEachMonth => _t('bizEachMonth', 'Your business each month');
  static String keepPer100(int pct) =>
      _f('keepPer100', 'You keep about \${pct} of every \$100 that comes in.', {'pct': '$pct'});
  static String get fixedCosts => _t('fixedCosts', 'Fixed costs');
  static String get variableCosts => _t('variableCosts', 'Variable costs');
  static String get editSetup => _t('editSetup', 'Edit setup');
  static String get whatIfTitle => _t('whatIfTitle', 'What if?');
  static String get thisMonthShort => _t('thisMonthShort', 'This month');
  static String get minimize => _t('minimize', 'Minimize');
  static String get expand => _t('expand', 'Expand');

  // ---- Update 1.5 ----
  static String get updateBusiness => _t('updateBusiness', 'Business mode: track profit, costs, customers and prices');
  static String get updateSpanish => _t('updateSpanish', 'Now in Spanish (Settings → Language)');
  static String get updateDemo => _t('updateDemo', 'Try a demo with sample data, your info stays untouched');
  static String get updatePanels => _t('updatePanels', 'On big screens, minimize any side panel');
  static String get addBusiness => _t('addBusiness', 'Add a business');
  static String get newBizTitle => _t('newBizTitle', 'Business mode');
  static String get newBizText => _t('newBizText', 'Track a small business next to (or instead of) your personal budget: profit, costs, customers, prices and a what-if estimator.');
  static String get newSpanishTitle => _t('newSpanishTitle', 'Español');
  static String get newSpanishText => _t('newSpanishText', 'ExpencyView is now in Spanish. Change it in Settings → Language.');
  static String get newDemoTitle => _t('newDemoTitle', 'Try a demo');
  static String get newDemoText => _t('newDemoText', 'Explore every screen with sample data. Your own info is never touched.');
  static String get newPanelsTitle => _t('newPanelsTitle', 'Tidy side panels');
  static String get newPanelsText => _t('newPanelsText', 'On a laptop or desktop, minimize any side panel you don\'t need.');

  // ---- Business page ----
  static String get perCustomerShort => _t('perCustomerShort', 'Money in per customer');
  static String get avgCommissionShort => _t('avgCommissionShort', 'Average commission');
  static String get breakEvenShort => _t('breakEvenShort', 'Customers to break even');

  // ---- Business: how you get paid ----
  static String get bizStyleQ => _t('bizStyleQ', 'How do you get paid?');
  static String get styleJobs => _t('styleJobs', 'Per job');
  static String get styleJobsSub => _t('styleJobsSub', 'Each customer is a job, like a tattoo, a haircut or a photo shoot. You plan them on a calendar.');
  static String get styleProducts => _t('styleProducts', 'I sell products');
  static String get styleProductsSub => _t('styleProductsSub', 'You make or stock products and sell them most days, like a bakery or a shop.');
  static String get styleNote => _t('styleNote', 'This changes what your business page shows. You can switch later in Edit setup.');

  // ---- Business: jobs calendar ----
  static String get calendarTitle => _t('calendarTitle', 'Jobs calendar');
  static String get earned => _t('earned', 'Earned');
  static String get planned => _t('planned', 'Planned');
  static String get earnedNote => _t('earnedNote', 'Jobs on days that have passed');
  static String get plannedNote => _t('plannedNote', 'Jobs still to come');
  static String jobsCount(int n) =>
      n == 1 ? _t('oneJob', '1 job') : _f('jobsCount', '{n} jobs', {'n': '$n'});
  static List<String> get weekdayInitials =>
      _t('weekdayInitials', 'M T W T F S S').split(' ');
  static String get previous => _t('previous', 'Previous');
  static String get pickMonth => _t('pickMonth', 'Go to a month');
  static String get calendarHint => _t('calendarHint', 'Tap a day to add jobs. Future days count as planned.');
  static String dayLabel(String date, String jobs, String amount) => _f(
    'dayLabel',
    '{date}: {jobs}, {amount}',
    {'date': date, 'jobs': jobs, 'amount': amount},
  );
  static String get noJobsDay => _t('noJobsDay', 'No jobs on this day yet.');
  static String get pickProduct => _t('pickProduct', 'Pick from your products');
  static String get pickProductNone => _t('pickProductNone', 'Add products (like "Small tattoo · \$80") to pick them here in one tap.');
  static String get somethingElse => _t('somethingElse', 'Something else');
  static String get jobName => _t('jobName', 'What was it?');
  static String get fewer => _t('fewer', 'One fewer');
  static String get more => _t('more', 'One more');
  static String get loggedBadge => _t('loggedBadge', 'Logged as money in');

  // ---- Business: logging months ----
  static String monthOverTitle(String month) =>
      _f('monthOverTitle', '{month} is over', {'month': month});
  static String monthOverBody(String jobs, String amount) => _f(
    'monthOverBody',
    'You had {jobs} for {amount}. Log it as money in? You can change the amount first, for example if a job was cancelled.',
    {'jobs': jobs, 'amount': amount},
  );
  static String get logIt => _t('logIt', 'Log it');
  static String get later => _t('later', 'Later');
  static String get pastRevenue => _t('pastRevenue', 'Past revenue');
  static String get pastRevenueEmpty => _t('pastRevenueEmpty', 'When a month ends, log what you made and it shows here.');
  static String get logMonth => _t('logMonth', 'Log a month');
  static String monthsReady(int n) => n == 1
      ? _t('monthReady', '1 finished month to log')
      : _f('monthsReady', '{n} finished months to log', {'n': '$n'});
  static String get month => _t('month', 'Month');
  static String get typedByHand => _t('typedByHand', 'Typed in');
  static String yearTotal(String year) =>
      _f('yearTotal', 'Total for {year}', {'year': year});

  // ---- Business: products ----
  static String get productsTitle => _t('productsTitle', 'Products');
  static String get productsEmptyJobs => _t('productsEmptyJobs', 'Add the jobs you offer and their price, like "XL tattoo · \$200". Then pick them on the calendar.');
  static String get productsEmptySell => _t('productsEmptySell', 'Add what you sell: its price, what each one costs you, and how many sell in a month.');
  static String get unitCost => _t('unitCost', 'What one costs you');
  static String get soldPerMonth => _t('soldPerMonth', 'Sold in an average month');
  static String productDetail(int n, String cost) => _f(
    'productDetail',
    'About {n} a month · costs {cost} each',
    {'n': '$n', 'cost': cost},
  );
  static String get productCostsLine => _t('productCostsLine', 'Cost of your products');
  static String get fromYourProducts => _t('fromYourProducts', 'Worked out from your products');
  static String get otherMoneyInEmpty => _t('otherMoneyInEmpty', 'Tips, grants or anything else that isn\'t a job or a product.');

  // ---- Business tour: steps ----
  static String get bizStepStyleTitle => _t('bizStepStyleTitle', 'How you get paid');
  static String get bizStepStyleSubtitle => _t('bizStepStyleSubtitle', 'Businesses that work per job and ones that sell products need different numbers.');
  static String get bizStepStyleShort => _t('bizStepStyleShort', 'How you get paid');
  static String get bizStepSellTitle => _t('bizStepSellTitle', 'What you sell');
  static String get bizStepSellJobs => _t('bizStepSellJobs', 'Add the jobs you do and what you charge. You\'ll pick from these on the calendar.');
  static String get bizStepSellProducts => _t('bizStepSellProducts', 'Add your products: the price, what each costs you, and how many sell in a month.');
  static String get bizStepSellShort => _t('bizStepSellShort', 'What you sell');
  static String get bizStepSpaceTitle => _t('bizStepSpaceTitle', 'Your space');
  static String get bizStepSpaceSubtitle => _t('bizStepSpaceSubtitle', 'Where you work: rent, bills, insurance and phone.');
  static String get bizStepSpaceShort => _t('bizStepSpaceShort', 'Your space');
  static String get bizStepSuppliesTitle => _t('bizStepSuppliesTitle', 'Supplies');
  static String get bizStepSuppliesSubtitle => _t('bizStepSuppliesSubtitle', 'What you use up doing the work. These go up when you\'re busier.');
  static String get bizStepSuppliesShort => _t('bizStepSuppliesShort', 'Supplies');
  static String get bizStepRunningTitle => _t('bizStepRunningTitle', 'Running the business');
  static String get bizStepRunningSubtitle => _t('bizStepRunningSubtitle', 'Software, accounting, licenses, loans and anyone you pay.');
  static String get bizStepRunningShort => _t('bizStepRunningShort', 'Running costs');
  static String get bizStepSellingTitle => _t('bizStepSellingTitle', 'Fees and marketing');
  static String get bizStepSellingSubtitle => _t('bizStepSellingSubtitle', 'What it costs to get paid and to be found.');
  static String get bizStepSellingShort => _t('bizStepSellingShort', 'Fees & marketing');
  static String get otherCosts => _t('otherCosts', 'Other costs');
  static String jobsToBreakEven(int n) => _f(
    'jobsToBreakEven',
    'About {n} jobs a month cover your costs.',
    {'n': '$n'},
  );
  static String get bizMoneyOutMonth => _t('bizMoneyOutMonth', 'Money out each month');

  // ---- Business: compare ----
  static String get whatComparing => _t('whatComparing', 'What are you comparing?');
  static String get egTopic => _t('egTopic', 'e.g. Flour, Ink, Ads');
  static String get topicOther => _t('topicOther', 'Other');
  static String get demoTopicFlour => _t('demoTopicFlour', 'Flour');
  static String get demoTopicAds => _t('demoTopicAds', 'Ads');
  static String optionsCount(int n) =>
      _f('optionsCount', '{n} options', {'n': '$n'});
}
