import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:expensive/business.dart';
import 'package:expensive/migration.dart';
import 'package:expensive/models.dart';
import 'package:expensive/store.dart';

void main() {
  group('Business calculations', () {
    final b = BusinessData(
      revenue: [
        BizLine(label: 'Sales', amount: 1000, cycle: BillingCycle.weekly),
      ],
      costs: [
        BizLine(label: 'Rent', amount: 1500),
        BizLine(label: 'Insurance', amount: 1200, cycle: BillingCycle.yearly),
        BizLine(label: 'Stock', amount: 800, kind: CostKind.variable),
      ],
      counts: [
        MonthCount(month: '2026-10', customers: 0),
        MonthCount(
          month: '2026-11',
          customers: 200,
          commissions: 4,
          commissionTotal: 300,
        ),
      ],
    );

    test('monthly totals, profit and margin', () {
      expect(b.monthlyRevenue, 4000); // weekly × 4
      expect(b.fixedCosts, 1600); // 1500 + 1200/12
      expect(b.variableCosts, 800);
      expect(b.monthlyCosts, 2400);
      expect(b.profit, 1600);
      expect(b.marginPercent, 40);
    });

    test('per customer and break-even', () {
      expect(b.revenuePerCustomer, 20); // 4000 / 200
      expect(b.variableCostPerCustomer, 4);
      expect(b.breakEvenCustomers, 100); // 1600 / (20 - 4)
      expect(b.counts.last.avgCommission, 75);
    });

    test('no revenue or customers gives safe answers', () {
      final empty = BusinessData();
      expect(empty.marginPercent, 0);
      expect(empty.revenuePerCustomer, isNull);
      expect(empty.breakEvenCustomers, isNull);
      expect(empty.ownerPay(50), 0);
    });

    test('owner pay never goes negative', () {
      expect(b.ownerPay(25), 400);
      final losing = BusinessData(costs: [BizLine(label: 'Rent', amount: 9)]);
      expect(losing.ownerPay(100), 0);
    });

    test('price history stays sorted; change percent', () {
      final p = Product(name: 'Loaf')
        ..setPrice(DateTime(2026, 6, 1), 7.5)
        ..setPrice(DateTime(2026, 1, 1), 6)
        ..setPrice(DateTime(2026, 6, 1), 7.2); // same day replaces
      expect(p.priceHistory.map((x) => x.price), [6, 7.2]);
      expect(p.currentPrice, 7.2);
      expect(p.priceChangePercent, closeTo(20, 1e-9));
    });

    test('JSON round trip', () {
      final again = BusinessData.fromJson(
        jsonDecode(jsonEncode(BusinessData.sample().toJson())),
      );
      expect(again.monthlyRevenue, BusinessData.sample().monthlyRevenue);
      expect(again.products.first.priceHistory.length, 3);
      expect(again.counts.length, 3);
      expect(again.options.length, 4);
      expect(again.options.first.proList, hasLength(2));
    });

    test('period totals, cost ratio, trend and estimator', () {
      final b = BusinessData(
        revenue: [BizLine(label: 'Sales', amount: 10000)],
        costs: [
          BizLine(label: 'Rent', amount: 3000),
          BizLine(label: 'Stock', amount: 2000, kind: CostKind.variable),
        ],
        counts: [
          MonthCount(month: '2026-10', customers: 80),
          MonthCount(
            month: '2026-11',
            customers: 100,
            commissions: 4,
            commissionTotal: 200,
          ),
        ],
      );
      expect(Period.week.of(b.profit), 1250);
      expect(Period.quarter.of(b.profit), 15000);
      expect(Period.year.of(b.profit), 60000);
      expect(b.costToRevenuePercent, 50);
      expect(b.customerChangePercent, 25);
      expect(b.latestAvgCommission, 50);
      // 100 → 120 customers: revenue 12000, variable 2400, fixed 3000,
      // 2 commissions × 50.
      final e = b.estimate(120, 2);
      expect(e.revenue, 12000);
      expect(e.costs, 2400 + 3000 + 100);
      expect(e.profit, 6500);
      expect(b.revenueWithPriceChange(10), closeTo(11000, 1e-9));
      expect(BusinessData().costToRevenuePercent, isNull);
      expect(BusinessData().estimate(10, 1).profit, 0);
    });

    test('compare options keep their pros and cons', () {
      final o = CompareOption(
        name: 'Flyers',
        group: CompareGroup.marketing,
        cost: 30,
        cycle: BillingCycle.weekly,
        pros: 'Cheap\n\n  Local ',
        cons: '',
      );
      expect(o.perMonth, 120);
      expect(o.proList, ['Cheap', 'Local']);
      expect(o.conList, isEmpty);
      final again = CompareOption.fromJson(
        jsonDecode(jsonEncode(o.toJson())) as Map<String, dynamic>,
      );
      expect(again.group, CompareGroup.marketing);
      expect(again.perMonth, 120);
    });
  });

  group('Migration', () {
    test('schema 1 → 2 keeps everything and adds defaults', () {
      final old = {'payAmount': 3000, 'darkMode': true};
      final out = migrate(old);
      expect(out['schema'], currentSchema);
      expect(out['mode'], 'personal');
      expect(out['darkMode'], isTrue);
      expect(old.containsKey('schema'), isFalse); // input untouched
    });

    test('newer schema is refused', () {
      expect(
        () => migrate({'schema': currentSchema + 1}),
        throwsA(isA<NewerSchemaException>()),
      );
    });

    test('launch: old save is backed up, migrated and re-saved', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final raw = jsonEncode({'payAmount': 2500, 'darkMode': true});
      final store = ExpenseStore.memory();
      await store.loadSavedForTest(raw, prefs);
      expect(store.darkMode, isTrue);
      expect(store.mode, AppMode.personal);
      expect(prefs.getString('${ExpenseStore.mainKey}_backup_s1'), raw);
    });

    test('newer or corrupt save is never overwritten', () async {
      final store = ExpenseStore.memory();
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await store.loadSavedForTest('{"schema": 99}', prefs);
      expect(store.loadProblem, contains('newer version'));
      await store.loadSavedForTest('not json', prefs);
      expect(store.loadProblem, isNotNull);
    });
  });

  group('Modes and demo', () {
    test('merged view adds owner pay to income; separate does not', () {
      final s = ExpenseStore.memory()
        ..loadForTest({'payAmount': 3000, 'payFrequency': 'monthly'});
      s.business = BusinessData(
        revenue: [BizLine(label: 'Sales', amount: 2000)],
      );
      s
        ..setMode(AppMode.both)
        ..setOwnerPayShare(50);
      expect(s.income, 3000);
      s.setBothView(BothView.merged);
      expect(s.income, 4000);
      expect(s.personalIncome, 3000);
    });

    test('mode and business survive a save', () {
      final s = ExpenseStore.memory()
        ..setMode(AppMode.business)
        ..business = BusinessData.sample();
      final again = ExpenseStore.memory()..loadForTest(s.toJsonForTest());
      expect(again.mode, AppMode.business);
      expect(again.business.name, 'Sample Bakery');
    });

    test('demo data never touches storage', () async {
      SharedPreferences.setMockInitialValues({
        ExpenseStore.mainKey: '{"payAmount": 1}',
      });
      final prefs = await SharedPreferences.getInstance();
      final demo = ExpenseStore.demo();
      demo
        ..setPayAmount(9999)
        ..saveNow();
      await demo.clearAllData();
      expect(demo.isDemo, isTrue);
      expect(prefs.getString(ExpenseStore.mainKey), '{"payAmount": 1}');
      expect(prefs.getKeys(), {ExpenseStore.mainKey});
    });
  });
}
