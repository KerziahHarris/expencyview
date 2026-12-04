import 'package:flutter_test/flutter_test.dart';

import 'package:expensive/finance.dart';

double grow(double monthly, double rate, int years) => growthByYear(
  deposit: monthly,
  cadence: DepositCadence.monthly,
  ratePercent: rate,
  years: years,
).last;

void main() {
  test('Car loans match the research examples', () {
    expect(loanPayment(30000, 6.35, 60), closeTo(585, 1));
    expect(loanTotal(30000, 6.35, 60), closeTo(35093, 5));
    expect(loanPayment(30000, 11.19, 72), closeTo(574, 1));
    expect(loanTotal(30000, 11.19, 72), closeTo(41324, 5));
    expect(loanTotal(30000, 21.62, 72), closeTo(53786, 5));
  });

  test(r'$100 a month grows like the research charts', () {
    expect(grow(100, 0.39, 20), closeTo(24957, 30));
    expect(grow(100, 4.2, 20), closeTo(37513, 30));
    expect(grow(100, 7, 20), closeTo(52093, 30));
    expect(grow(100, 7, 30), closeTo(121997, 50));
    expect(grow(100, 4.2, 30), closeTo(71934, 50));
    expect(grow(100, 0.39, 30), closeTo(38184, 50));
    // Starting earlier beats putting in more later.
    expect(grow(100, 7, 40), closeTo(262481, 300));
    expect(grow(200, 7, 30), closeTo(243994, 300));
  });

  test('Flat growth only pays on what you put in', () {
    final flat = growthByYear(
      deposit: 0,
      cadence: DepositCadence.monthly,
      ratePercent: 7,
      years: 30,
      start: 5000,
      compound: false,
    ).last;
    expect(flat, closeTo(15500, 1)); // 5000 × (1 + 0.07 × 30)
  });

  test('Credit card minimum-payment treadmill', () {
    final months = monthsToPayOff(6678, 150, 22.36)!;
    expect(months, inInclusiveRange(96, 100)); // ~98 billing cycles
    expect(
      payoffInterest(6678, 150, 22.36)!,
      closeTo(7700, 50),
    ); // "nearly $8,000"
    expect(monthsToPayOff(6678, 100, 22.36), isNull); // never paid off
  });

  test('Payday fee as a yearly rate', () {
    expect(feeAsApr(15, 14), closeTo(391, 1));
  });

  test('Savings vs rising prices', () {
    final (balance, change) = afterInflation(5000, 0.39);
    expect(balance, closeTo(5019.5, 0.1));
    expect(change, lessThan(-160)); // buys ~$170 less
  });
}
