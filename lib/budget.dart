/// Recommended monthly budget, split into everyday categories.
///
/// The starting shares are loosely based on how the average U.S. household
/// spends its money (BLS Consumer Expenditure Survey) blended with the common
/// "needs / wants / savings" guideline. Categories that grow with each person
/// (groceries, toiletries, clothing...) get more weight for bigger households;
/// everything is then rescaled so the lines always add up to the income.
library;

import 'strings.dart';

enum BudgetGroup {
  needs,
  wants,
  savings;

  String get label => switch (this) {
    needs => L.groupNeeds,
    wants => L.groupWants,
    savings => L.groupSavings,
  };

  String get blurb => switch (this) {
    needs => L.groupNeedsBlurb,
    wants => L.groupWantsBlurb,
    savings => L.groupSavingsBlurb,
  };
}

class BudgetCategory {
  const BudgetCategory(
    this.group,
    this.name,
    this.examples,
    this.basePercent, {
    this.perPerson = false,
  });

  /// [name] in the app language ([name] itself stays English: it builds [id]).
  String get label => switch (name) {
    'Housing' => L.catHousing,
    'Utilities' => L.catUtilities,
    'Phone' => L.catPhone,
    'Internet' => L.catInternet,
    'Groceries' => L.catGroceries,
    'Transportation' => L.catTransportation,
    'Health care' => L.catHealthCare,
    'Toiletries' => L.catToiletries,
    'Personal care' => L.catPersonalCare,
    'Household supplies' => L.catHouseholdSupplies,
    'Clothing' => L.catClothing,
    'Dining out' => L.catDiningOut,
    'Entertainment' => L.catEntertainment,
    'Gifts & donations' => L.catGiftsDonations,
    'Miscellaneous' => L.catMiscellaneous,
    'Emergency fund' => L.catEmergencyFund,
    'Savings' => L.catSavings,
    'Retirement' => L.catRetirement,
    'Extra debt payments' => L.catExtraDebtPayments,
    _ => name,
  };

  /// [examples] in the app language.
  String get examplesLabel => switch (name) {
    'Housing' => L.catHousingEx,
    'Utilities' => L.catUtilitiesEx,
    'Phone' => L.catPhoneEx,
    'Internet' => L.catInternetEx,
    'Groceries' => L.catGroceriesEx,
    'Transportation' => L.catTransportationEx,
    'Health care' => L.catHealthCareEx,
    'Toiletries' => L.catToiletriesEx,
    'Personal care' => L.catPersonalCareEx,
    'Household supplies' => L.catHouseholdSuppliesEx,
    'Clothing' => L.catClothingEx,
    'Dining out' => L.catDiningOutEx,
    'Entertainment' => L.catEntertainmentEx,
    'Gifts & donations' => L.catGiftsDonationsEx,
    'Miscellaneous' => L.catMiscellaneousEx,
    'Emergency fund' => L.catEmergencyFundEx,
    'Savings' => L.catSavingsEx,
    'Retirement' => L.catRetirementEx,
    'Extra debt payments' => L.catExtraDebtPaymentsEx,
    _ => examples,
  };

  final BudgetGroup group;
  final String name;

  /// What typically goes in it, shown under the name.
  final String examples;

  /// Share of take-home pay for a one-person household.
  final double basePercent;

  /// Grows with household size.
  final bool perPerson;

  /// Stable key for saved data, e.g. "toiletries-personal-care".
  String get id => name
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');
}

const budgetCategories = [
  BudgetCategory(
    BudgetGroup.needs,
    'Housing',
    'Rent or mortgage, property tax, home or renters insurance',
    27,
  ),
  BudgetCategory(
    BudgetGroup.needs,
    'Utilities',
    'Electricity, natural gas, water, trash',
    6,
  ),
  BudgetCategory(BudgetGroup.needs, 'Phone', 'Cell phone plan', 1.5),
  BudgetCategory(BudgetGroup.needs, 'Internet', 'Home internet', 1.5),
  BudgetCategory(
    BudgetGroup.needs,
    'Groceries',
    'Food and drinks to cook at home',
    9,
    perPerson: true,
  ),
  BudgetCategory(
    BudgetGroup.needs,
    'Transportation',
    'Car payment, gas, car insurance, upkeep, transit',
    11,
  ),
  BudgetCategory(
    BudgetGroup.needs,
    'Health care',
    'Insurance premiums, copays, prescriptions',
    6,
    perPerson: true,
  ),
  BudgetCategory(
    BudgetGroup.needs,
    'Toiletries',
    'Toothpaste, soap, shampoo, deodorant',
    0.8,
    perPerson: true,
  ),
  BudgetCategory(
    BudgetGroup.needs,
    'Personal care',
    'Haircuts, skin care, grooming',
    0.7,
    perPerson: true,
  ),
  BudgetCategory(
    BudgetGroup.needs,
    'Household supplies',
    'Toilet paper, paper towels, cleaning supplies, laundry detergent',
    1.5,
    perPerson: true,
  ),
  BudgetCategory(
    BudgetGroup.needs,
    'Clothing',
    'Clothes, shoes, seasonal items',
    2.5,
    perPerson: true,
  ),
  BudgetCategory(
    BudgetGroup.wants,
    'Dining out',
    'Restaurants, takeout, coffee',
    4,
  ),
  BudgetCategory(
    BudgetGroup.wants,
    'Entertainment',
    'Streaming, hobbies, outings',
    4,
  ),
  BudgetCategory(
    BudgetGroup.wants,
    'Gifts & donations',
    'Birthdays, holidays, charity',
    2,
  ),
  BudgetCategory(
    BudgetGroup.wants,
    'Miscellaneous',
    'Small unexpected costs, travel',
    3.5,
  ),
  BudgetCategory(
    BudgetGroup.savings,
    'Emergency fund',
    'Aim for 3–6 months of expenses',
    7,
  ),
  BudgetCategory(
    BudgetGroup.savings,
    'Savings',
    'Goals like a car, a trip or a home',
    5,
  ),
  BudgetCategory(BudgetGroup.savings, 'Retirement', '401(k), IRA', 4),
  BudgetCategory(
    BudgetGroup.savings,
    'Extra debt payments',
    'Credit cards and loans, above the minimum',
    3,
  ),
];

class BudgetLine {
  const BudgetLine(this.category, this.percent, this.amount);
  final BudgetCategory category;

  /// Share of income, 0–100.
  final double percent;

  /// Monthly amount.
  final double amount;
}

/// Largest household size the budget accepts.
const maxHousehold = 50;

/// Extra weight per additional person for [BudgetCategory.perPerson] lines.
const _perPersonGrowth = 0.3;

/// Splits [income] (monthly) across [budgetCategories] for a household of
/// [people]. The lines always add up to [income].
List<BudgetLine> recommendedBudget(double income, int people) {
  final n = people.clamp(1, maxHousehold);
  final weights = [
    for (final c in budgetCategories)
      c.basePercent * (c.perPerson ? 1 + _perPersonGrowth * (n - 1) : 1),
  ];
  final total = weights.fold<double>(0, (a, b) => a + b);
  return [
    for (var i = 0; i < budgetCategories.length; i++)
      BudgetLine(
        budgetCategories[i],
        weights[i] / total * 100,
        income * weights[i] / total,
      ),
  ];
}
