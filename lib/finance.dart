/// Benchmark rates and money math for the Learn and Calculator tabs.
///
/// Every rate here is a dated, general U.S. average taken from the research
/// reports for this update. They are educational estimates, not advice, and
/// they go out of date: update this one file (and [benchmarkDate]) when new
/// averages come out.
library;

import 'dart:math' as math;

/// Shown next to every benchmark so readers know how old the numbers are.
const benchmarkDate = 'late-2026 U.S. averages';

/// One named benchmark rate (percent per year).
class Benchmark {
  const Benchmark(this.label, this.rate, {this.note, this.shortName});
  final String label;

  /// Shorter name for small buttons (falls back to [label]).
  final String? shortName;
  String get short => shortName ?? label;

  /// Percent per year, e.g. 22.36 for 22.36%.
  final double rate;
  final String? note;
}

// ---- Borrowing (what loans and cards charge you each year) ----

const creditCardApr = Benchmark('Credit card', 22.36, shortName: 'Credit card');
const newCarApr = Benchmark('New car loan', 6.35, shortName: 'New car');
const usedCarApr = Benchmark('Used car loan', 11.19, shortName: 'Used car');
const poorCreditUsedCarApr = Benchmark(
  'Used car, poor credit',
  21.62,
  shortName: 'Poor credit',
);
const mortgage30Apr = Benchmark('30-year mortgage', 7.21);
const mortgage15Apr = Benchmark('15-year mortgage', 6.54);
const personalLoanApr = Benchmark('Personal loan', 11.86);

/// A typical payday loan: $15 fee per $100 borrowed for 14 days.
const paydayFeePer100 = 15.0;
const paydayDays = 14;

// ---- Saving (what accounts pay you each year) ----

const bigBankSavings = Benchmark(
  'Big walk-in bank',
  0.01,
  shortName: 'Big bank',
);
const avgSavings = Benchmark(
  'Average bank savings',
  0.39,
  shortName: 'Average bank',
);
const onlineHighRate = Benchmark(
  'Online high-rate savings',
  4.20,
  shortName: 'Online high-rate',
  note: 'Rate can change',
);
const topHighRate = Benchmark(
  'Top online high-rate savings',
  4.70,
  shortName: 'Top online',
);
const oneYearCd = Benchmark(
  '1-year CD (certificate of deposit)',
  5.10,
  shortName: '1-year CD',
);
const stocksReal = Benchmark(
  'Stock market, after rising prices',
  7.0,
  shortName: 'Stocks, after prices',
  note: 'Long-run estimate',
);
const stocksNominal = Benchmark(
  'Stock market, long-run average',
  10.0,
  shortName: 'Stocks, average',
  note: 'Long-run estimate',
);

/// How fast everyday prices rose (inflation), percent per year.
const inflationRate = 3.91;

/// Growth rate presets offered in the Calculator.
const growthPresets = [avgSavings, onlineHighRate, stocksReal, stocksNominal];

/// Loan rate presets offered in the Calculator.
const loanPresets = [
  newCarApr,
  usedCarApr,
  poorCreditUsedCarApr,
  creditCardApr,
];

/// Government deposit protection limit (FDIC for banks, NCUA for credit
/// unions), per person, per bank.
const depositProtectionLimit = 250000.0;

// ---------------------------------------------------------------------------
// Math
// ---------------------------------------------------------------------------

/// How often money is added (used by the savings builder).
enum DepositCadence {
  weekly('Weekly', 52),
  biweekly('Every 2 weeks', 26),
  monthly('Monthly', 12);

  const DepositCadence(this.label, this.perYear);
  final String label;
  final int perYear;
}

/// Balance at the end of each year when adding [deposit] every
/// [cadence] at [ratePercent] a year, starting from [start].
///
/// [compound] true = "snowball" growth: interest also earns interest
/// (compounded monthly). false = "flat" growth: interest is only paid on the
/// money you put in. Index 0 is the starting balance.
List<double> growthByYear({
  required double deposit,
  required DepositCadence cadence,
  required double ratePercent,
  required int years,
  double start = 0,
  bool compound = true,
}) {
  final monthlyDeposit = deposit * cadence.perYear / 12;
  final r = ratePercent / 100 / 12;
  var principal = start; // money put in
  var interest = 0.0; // interest earned so far
  final out = <double>[start];
  for (var m = 1; m <= years * 12; m++) {
    final base = compound ? principal + interest : principal;
    interest += base * r;
    principal += monthlyDeposit;
    if (m % 12 == 0) out.add(principal + interest);
  }
  return out;
}

/// Total of the money put in over [years] (no growth).
double totalDeposited({
  required double deposit,
  required DepositCadence cadence,
  required int years,
  double start = 0,
}) => start + deposit * cadence.perYear * years;

/// Monthly payment for a loan of [amount] at [aprPercent] over [months].
double loanPayment(double amount, double aprPercent, int months) {
  if (months <= 0) return 0;
  final i = aprPercent / 100 / 12;
  if (i == 0) return amount / months;
  return amount * i / (1 - math.pow(1 + i, -months));
}

/// What a loan costs in total (payments × months).
double loanTotal(double amount, double aprPercent, int months) =>
    loanPayment(amount, aprPercent, months) * months;

/// Months to pay off a card [balance] paying [payment] a month at
/// [aprPercent], with no new charges. null = the payment doesn't even cover
/// the interest, so the balance never goes down.
int? monthsToPayOff(double balance, double payment, double aprPercent) {
  final i = aprPercent / 100 / 12;
  if (balance <= 0) return 0;
  if (payment <= balance * i) return null;
  if (i == 0) return (balance / payment).ceil();
  final n = -math.log(1 - balance * i / payment) / math.log(1 + i);
  return n.ceil();
}

/// Interest paid while paying off a card (see [monthsToPayOff]).
double? payoffInterest(double balance, double payment, double aprPercent) {
  final i = aprPercent / 100 / 12;
  var b = balance;
  var paid = 0.0;
  for (var m = 0; m < 1200 && b > 0.005; m++) {
    final interest = b * i;
    if (payment <= interest) return null;
    b += interest;
    final pay = math.min(payment, b);
    b -= pay;
    paid += pay;
  }
  return paid - balance;
}

/// A flat fee for a short loan, written as a yearly rate (APR).
/// e.g. $15 per $100 for 14 days ≈ 391%.
double feeAsApr(double feePer100, int days) =>
    feePer100 / 100 * 365 / days * 100;

/// What [amount] can buy after a year when it earns [ratePercent] but prices
/// rise by [inflationPercent]: (new balance, lost buying power in today's $).
(double balance, double buyingPowerChange) afterInflation(
  double amount,
  double ratePercent, {
  double inflationPercent = inflationRate,
}) {
  final balance = amount * (1 + ratePercent / 100);
  final realValue = balance / (1 + inflationPercent / 100);
  return (balance, realValue - amount);
}
