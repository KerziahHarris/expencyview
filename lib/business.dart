/// Business side of ExpencyView (see PLAN.md): data for a small business and
/// the monthly calculations on it. Pure Dart, no UI.
library;

import 'dart:math' as math;

import 'models.dart';
import 'strings.dart';

/// How the app is used.
enum AppMode { personal, business, both }

/// In "both" mode: keep personal and business apart, or add owner pay from
/// the business to personal income.
enum BothView { separate, merged }

enum CostKind { fixed, variable }

/// What kind of business it is; the setup tour suggests lines to match.
enum BizType { shop, services, online, sales, other }

/// How the business makes money. The two are shown very differently:
/// [jobs] fills a calendar with each job (a tattoo, a haircut, a shoot);
/// [products] works from average sales of each product (a bakery).
enum BizStyle { jobs, products }

/// Length of time a monthly figure is shown for. Months are 4 weeks, the
/// same as the personal math.
enum Period {
  week(1 / 4),
  month(1),
  quarter(3),
  year(12);

  const Period(this.months);
  final double months;

  /// [monthly] spread over this period.
  double of(double monthly) => monthly * months;
}

/// One job on the calendar: [qty] × [price] on [date]. Days in the future
/// are planned; past ones count as earned.
class Job {
  Job({
    String? id,
    required DateTime date,
    required this.label,
    required this.price,
    this.qty = 1,
    this.productId,
  }) : id = id ?? newId(),
       date = dateOnly(date);

  final String id;
  DateTime date;
  String label;
  double price;
  int qty;

  /// The product it was picked from, if any.
  String? productId;

  double get total => price * qty;

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String().substring(0, 10),
    'label': label,
    'price': price,
    'qty': qty,
    'productId': ?productId,
  };

  factory Job.fromJson(Map<String, dynamic> j) => Job(
    id: j['id'] as String?,
    date: DateTime.tryParse(j['date'] as String? ?? '') ?? DateTime(2000),
    label: j['label'] as String? ?? '',
    price: (j['price'] as num?)?.toDouble() ?? 0,
    qty: (j['qty'] as num?)?.toInt() ?? 1,
    productId: j['productId'] as String?,
  );
}

/// A finished month's revenue, logged as money in ("YYYY-MM").
class LoggedMonth {
  LoggedMonth({required this.month, required this.amount, this.jobs = 0});

  final String month;
  double amount;

  /// How many jobs it was made from (0 when typed in by hand).
  int jobs;

  Map<String, dynamic> toJson() => {
    'month': month,
    'amount': amount,
    'jobs': jobs,
  };

  factory LoggedMonth.fromJson(Map<String, dynamic> j) => LoggedMonth(
    month: j['month'] as String? ?? '',
    amount: (j['amount'] as num?)?.toDouble() ?? 0,
    jobs: (j['jobs'] as num?)?.toInt() ?? 0,
  );
}

/// First and last day (inclusive) of [p] around [day]: the Monday-start
/// week, calendar month, quarter or year.
(DateTime, DateTime) periodRange(Period p, DateTime day) {
  final d = dateOnly(day);
  return switch (p) {
    Period.week => (
      d.subtract(Duration(days: d.weekday - 1)),
      d.add(Duration(days: 7 - d.weekday)),
    ),
    Period.month => (
      DateTime(d.year, d.month),
      DateTime(d.year, d.month + 1, 0),
    ),
    Period.quarter => (
      DateTime(d.year, (d.month - 1) ~/ 3 * 3 + 1),
      DateTime(d.year, (d.month - 1) ~/ 3 * 3 + 4, 0),
    ),
    Period.year => (DateTime(d.year), DateTime(d.year, 12, 31)),
  };
}

/// What a comparison option is for (business Compare tab).
enum CompareGroup { supplies, marketing }

/// One choice being weighed, e.g. "Supplier A" or "Flyers": its cost and
/// the pros and cons the owner wrote down (one per line).
class CompareOption {
  CompareOption({
    String? id,
    required this.name,
    this.group = CompareGroup.supplies,
    this.cost = 0,
    this.cycle = BillingCycle.monthly,
    this.pros = '',
    this.cons = '',
    this.topic = '',
  }) : id = id ?? newId();

  final String id;
  String name;
  CompareGroup group;

  /// What is being compared, e.g. "Flour"; options with the same topic
  /// share a container.
  String topic;
  double cost;
  BillingCycle cycle;
  String pros;
  String cons;

  double get perMonth => cost * cycle.perMonth;

  static List<String> _lines(String text) =>
      text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

  List<String> get proList => _lines(pros);
  List<String> get conList => _lines(cons);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'group': group.name,
    'cost': cost,
    'cycle': cycle.name,
    'pros': pros,
    'cons': cons,
    'topic': topic,
  };

  factory CompareOption.fromJson(Map<String, dynamic> j) => CompareOption(
    id: j['id'] as String?,
    name: j['name'] as String? ?? '',
    group: CompareGroup.values.firstWhere(
      (g) => g.name == j['group'],
      orElse: () => CompareGroup.supplies,
    ),
    cost: (j['cost'] as num?)?.toDouble() ?? 0,
    cycle: BillingCycle.values.firstWhere(
      (c) => c.name == j['cycle'],
      orElse: () => BillingCycle.monthly,
    ),
    pros: j['pros'] as String? ?? '',
    cons: j['cons'] as String? ?? '',
    topic: j['topic'] as String? ?? '',
  );
}

/// Result of the customer / commission estimator (all per month).
class Estimate {
  const Estimate({
    required this.revenue,
    required this.variableCosts,
    required this.fixedCosts,
    required this.commissions,
  });

  final double revenue;
  final double variableCosts;
  final double fixedCosts;
  final double commissions;

  double get costs => variableCosts + fixedCosts + commissions;
  double get profit => revenue - costs;
}

/// One revenue or cost line: an amount charged every [cycle].
class BizLine {
  BizLine({
    String? id,
    required this.label,
    required this.amount,
    this.cycle = BillingCycle.monthly,
    this.kind = CostKind.fixed,
    this.tourKey,
  }) : id = id ?? newId();

  final String id;
  String label;

  /// Set on lines made by the setup tour (e.g. "fixed.rent"), so running it
  /// again updates them instead of adding copies.
  final String? tourKey;
  double amount;
  BillingCycle cycle;

  /// Only meaningful for costs.
  CostKind kind;

  double get perMonth => amount * cycle.perMonth;

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'amount': amount,
    'cycle': cycle.name,
    'kind': kind.name,
    'tourKey': ?tourKey,
  };

  factory BizLine.fromJson(Map<String, dynamic> j) => BizLine(
    id: j['id'] as String?,
    label: j['label'] as String? ?? '',
    amount: (j['amount'] as num?)?.toDouble() ?? 0,
    cycle: BillingCycle.values.firstWhere(
      (c) => c.name == j['cycle'],
      orElse: () => BillingCycle.monthly,
    ),
    kind: CostKind.values.firstWhere(
      (k) => k.name == j['kind'],
      orElse: () => CostKind.fixed,
    ),
    tourKey: j['tourKey'] as String?,
  );
}

/// A price on a given day.
class PricePoint {
  const PricePoint(this.date, this.price);
  final DateTime date;
  final double price;

  Map<String, dynamic> toJson() => {
    'date': dateOnly(date).toIso8601String().substring(0, 10),
    'price': price,
  };

  factory PricePoint.fromJson(Map<String, dynamic> j) => PricePoint(
    DateTime.tryParse(j['date'] as String? ?? '') ?? DateTime(2000),
    (j['price'] as num?)?.toDouble() ?? 0,
  );
}

/// A product or service and how its price changed over time.
class Product {
  Product({
    String? id,
    required this.name,
    List<PricePoint>? prices,
    this.unitCost = 0,
    this.perMonth = 0,
  }) : id = id ?? newId(),
       priceHistory = [...?prices]..sort((a, b) => a.date.compareTo(b.date));

  final String id;
  String name;

  /// Sell-products style: what one costs to make or buy, and how many
  /// sell in an average month.
  double unitCost;
  int perMonth;

  double get monthlyRevenue => (currentPrice ?? 0) * perMonth;
  double get monthlyCost => unitCost * perMonth;

  /// Oldest first.
  final List<PricePoint> priceHistory;

  double? get currentPrice => priceHistory.lastOrNull?.price;

  /// Adds a price, keeping the list in date order (same day replaces it).
  void setPrice(DateTime date, double price) {
    final day = dateOnly(date);
    priceHistory
      ..removeWhere((p) => dateOnly(p.date) == day)
      ..add(PricePoint(day, price))
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  /// Percent change from the first to the latest price; null with fewer
  /// than two prices or a first price of 0.
  double? get priceChangePercent {
    if (priceHistory.length < 2) return null;
    final first = priceHistory.first.price;
    if (first == 0) return null;
    return (priceHistory.last.price - first) / first * 100;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'prices': priceHistory.map((p) => p.toJson()).toList(),
    'unitCost': unitCost,
    'perMonth': perMonth,
  };

  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id: j['id'] as String?,
    name: j['name'] as String? ?? '',
    prices: (j['prices'] as List? ?? const [])
        .map((e) => PricePoint.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    unitCost: (j['unitCost'] as num?)?.toDouble() ?? 0,
    perMonth: (j['perMonth'] as num?)?.toInt() ?? 0,
  );
}

/// Customer and commission counts for one month ("YYYY-MM").
class MonthCount {
  MonthCount({
    required this.month,
    this.customers = 0,
    this.commissions = 0,
    this.commissionTotal = 0,
  });

  final String month;
  int customers;

  /// Number of commissioned sales and the total commission paid on them.
  int commissions;
  double commissionTotal;

  double? get avgCommission =>
      commissions > 0 ? commissionTotal / commissions : null;

  Map<String, dynamic> toJson() => {
    'month': month,
    'customers': customers,
    'commissions': commissions,
    'commissionTotal': commissionTotal,
  };

  factory MonthCount.fromJson(Map<String, dynamic> j) => MonthCount(
    month: j['month'] as String? ?? '',
    customers: (j['customers'] as num?)?.toInt() ?? 0,
    commissions: (j['commissions'] as num?)?.toInt() ?? 0,
    commissionTotal: (j['commissionTotal'] as num?)?.toDouble() ?? 0,
  );
}

String monthKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}';

/// Everything about the user's business, with monthly calculations.
class BusinessData {
  BusinessData({
    this.name = '',
    this.type = BizType.other,
    List<BizLine>? revenue,
    List<BizLine>? costs,
    List<Product>? products,
    List<MonthCount>? counts,
    List<CompareOption>? options,
    this.style = BizStyle.products,
    List<Job>? jobs,
    List<LoggedMonth>? logged,
  }) : options = options ?? [],
       jobs = jobs ?? [],
       logged = (logged ?? [])..sort((a, b) => a.month.compareTo(b.month)),
       revenue = revenue ?? [],
       costs = costs ?? [],
       products = products ?? [],
       counts = (counts ?? [])..sort((a, b) => a.month.compareTo(b.month));

  String name;
  BizType type;
  final List<BizLine> revenue;
  final List<BizLine> costs;
  final List<Product> products;

  /// Oldest month first.
  final List<MonthCount> counts;

  /// Choices being compared on the Compare tab.
  final List<CompareOption> options;

  BizStyle style;

  /// Calendar jobs (jobs style).
  final List<Job> jobs;

  /// Finished months logged as money in, oldest first.
  final List<LoggedMonth> logged;

  bool get isJobs => style == BizStyle.jobs;

  bool get isEmpty =>
      jobs.isEmpty &&
      logged.isEmpty &&
      revenue.isEmpty &&
      costs.isEmpty &&
      products.isEmpty &&
      counts.isEmpty &&
      options.isEmpty;

  /// Extra money-in lines (anything not from jobs or products).
  double get otherRevenue => revenue.fold(0, (s, l) => s + l.perMonth);

  /// Monthly money in from products (sell-products style).
  double get productRevenue =>
      isJobs ? 0 : products.fold(0, (s, p) => s + p.monthlyRevenue);

  /// Monthly cost of the products sold (sell-products style).
  double get productCosts =>
      isJobs ? 0 : products.fold(0, (s, p) => s + p.monthlyCost);

  /// Money in for this month: jobs (or the logged amount) for the jobs
  /// style, average sales for the products style, plus other lines.
  double get monthlyRevenue => revenueFor(Period.month, DateTime.now());

  double get lineCosts => costs.fold(0, (s, l) => s + l.perMonth);
  double get monthlyCosts => lineCosts + productCosts;
  double get fixedCosts => costs
      .where((c) => c.kind == CostKind.fixed)
      .fold(0, (s, l) => s + l.perMonth);
  double get variableCosts =>
      productCosts +
      costs
          .where((c) => c.kind == CostKind.variable)
          .fold(0, (s, l) => s + l.perMonth);

  // ---- Jobs calendar ----

  List<Job> jobsOn(DateTime day) {
    final d = dateOnly(day);
    return [for (final j in jobs) if (j.date == d) j];
  }

  List<Job> jobsBetween(DateTime from, DateTime to) => [
    for (final j in jobs)
      if (!j.date.isBefore(from) && !j.date.isAfter(to)) j,
  ];

  static double sumJobs(Iterable<Job> list) =>
      list.fold(0, (s, j) => s + j.total);

  LoggedMonth? loggedFor(String month) =>
      logged.where((m) => m.month == month).firstOrNull;

  /// Money in from jobs (or the logged amount) for one month.
  double jobMonthRevenue(DateTime month) {
    final l = loggedFor(monthKey(month));
    if (l != null) return l.amount;
    final (a, b) = periodRange(Period.month, month);
    return sumJobs(jobsBetween(a, b));
  }

  /// Money in for [p] around [day].
  double revenueFor(Period p, DateTime day) {
    if (!isJobs) return p.of(productRevenue + otherRevenue);
    final (from, to) = periodRange(p, day);
    double total;
    if (p == Period.week) {
      total = sumJobs(jobsBetween(from, to));
    } else {
      total = 0;
      for (var m = from; !m.isAfter(to); m = DateTime(m.year, m.month + 1)) {
        total += jobMonthRevenue(m);
      }
    }
    return total + p.of(otherRevenue);
  }

  double profitFor(Period p, DateTime day) =>
      revenueFor(p, day) - p.of(monthlyCosts);

  /// Finished months that have jobs but haven't been logged yet, oldest
  /// first.
  List<DateTime> monthsToLog(DateTime today) {
    final thisMonth = DateTime(today.year, today.month);
    final months = <String, DateTime>{};
    for (final j in jobs) {
      final m = DateTime(j.date.year, j.date.month);
      if (m.isBefore(thisMonth) && loggedFor(monthKey(m)) == null) {
        months[monthKey(m)] = m;
      }
    }
    return months.values.toList()..sort();
  }

  /// Logs [month] as money in ([amount] defaults to its jobs).
  void logMonth(DateTime month, {double? amount}) {
    final (a, b) = periodRange(Period.month, month);
    final list = jobsBetween(a, b);
    final key = monthKey(month);
    logged
      ..removeWhere((m) => m.month == key)
      ..add(
        LoggedMonth(
          month: key,
          amount: amount ?? sumJobs(list),
          jobs: list.fold(0, (s, j) => s + j.qty),
        ),
      )
      ..sort((x, y) => x.month.compareTo(y.month));
  }

  double get profit => monthlyRevenue - monthlyCosts;

  /// Profit as a percent of revenue (0 with no revenue).
  double get marginPercent =>
      monthlyRevenue == 0 ? 0 : profit / monthlyRevenue * 100;

  /// Costs as a percent of revenue; null with no revenue. Under 100 means
  /// the business keeps some of each dollar it brings in.
  double? get costToRevenuePercent =>
      monthlyRevenue == 0 ? null : monthlyCosts / monthlyRevenue * 100;

  /// The month before [latestCustomerMonth] that had customers.
  MonthCount? get previousCustomerMonth {
    final withCustomers = counts.where((c) => c.customers > 0).toList();
    return withCustomers.length < 2
        ? null
        : withCustomers[withCustomers.length - 2];
  }

  /// Percent change in customers between the last two counted months.
  double? get customerChangePercent {
    final now = latestCustomerMonth, before = previousCustomerMonth;
    if (now == null || before == null) return null;
    return (now.customers - before.customers) / before.customers * 100;
  }

  /// Average commission from the latest month that had any.
  double? get latestAvgCommission =>
      counts.lastWhereOrNull((c) => c.commissions > 0)?.avgCommission;

  /// Rough month with [customers] customers and [commissions] commissioned
  /// sales, using this business's own averages. Revenue and variable costs
  /// scale with customers; fixed costs stay the same.
  Estimate estimate(int customers, int commissions) => Estimate(
    revenue: (revenuePerCustomer ?? 0) * customers,
    variableCosts: (variableCostPerCustomer ?? 0) * customers,
    fixedCosts: fixedCosts,
    commissions: (latestAvgCommission ?? 0) * commissions,
  );

  /// Monthly revenue if every price changed by [percent] and customers
  /// bought the same amount (a rough estimate: real customers may react).
  double revenueWithPriceChange(double percent) =>
      monthlyRevenue * (1 + percent / 100);

  /// The latest month with at least one customer.
  MonthCount? get latestCustomerMonth =>
      counts.lastWhereOrNull((c) => c.customers > 0);

  double? get revenuePerCustomer {
    final m = latestCustomerMonth;
    return m == null ? null : monthlyRevenue / m.customers;
  }

  double? get variableCostPerCustomer {
    final m = latestCustomerMonth;
    return m == null ? null : variableCosts / m.customers;
  }

  /// Customers needed each month to cover fixed costs; null when unknown or
  /// when each customer doesn't cover their own variable cost.
  int? get breakEvenCustomers {
    final rev = revenuePerCustomer, varCost = variableCostPerCustomer;
    if (rev == null || varCost == null) return null;
    final perCustomer = rev - varCost;
    if (perCustomer <= 0) return null;
    return (fixedCosts / perCustomer).ceil();
  }

  /// Monthly owner pay that moves to personal income in merged view.
  double ownerPay(double sharePercent) =>
      math.max(profit, 0) * sharePercent.clamp(0, 100) / 100;

  /// Counts for a month, created if missing.
  MonthCount countFor(String month) {
    final found = counts.where((c) => c.month == month).firstOrNull;
    if (found != null) return found;
    final created = MonthCount(month: month);
    counts
      ..add(created)
      ..sort((a, b) => a.month.compareTo(b.month));
    return created;
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'type': type.name,
    'revenue': revenue.map((l) => l.toJson()).toList(),
    'costs': costs.map((l) => l.toJson()).toList(),
    'products': products.map((p) => p.toJson()).toList(),
    'counts': counts.map((c) => c.toJson()).toList(),
    'options': options.map((o) => o.toJson()).toList(),
    'style': style.name,
    'jobs': jobs.map((j) => j.toJson()).toList(),
    'logged': logged.map((m) => m.toJson()).toList(),
  };

  factory BusinessData.fromJson(Map<String, dynamic> j) {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) f) =>
        (j[key] as List? ?? const [])
            .map((e) => f(Map<String, dynamic>.from(e as Map)))
            .toList();
    return BusinessData(
      name: j['name'] as String? ?? '',
      type: BizType.values.firstWhere(
        (t) => t.name == j['type'],
        orElse: () => BizType.other,
      ),
      revenue: list('revenue', BizLine.fromJson),
      costs: list('costs', BizLine.fromJson),
      products: list('products', Product.fromJson),
      counts: list('counts', MonthCount.fromJson),
      options: list('options', CompareOption.fromJson),
      style: BizStyle.values.firstWhere(
        (s) => s.name == j['style'],
        orElse: () => BizStyle.products,
      ),
      jobs: list('jobs', Job.fromJson),
      logged: list('logged', LoggedMonth.fromJson),
    );
  }

  /// Sample data for demo mode (a small bakery), in the app language.
  factory BusinessData.sample() => BusinessData(
    name: L.demoBizName,
    type: BizType.shop,
    revenue: [BizLine(label: L.demoBizCatering, amount: 1500)],
    costs: [
      BizLine(label: L.demoBizRent, amount: 2200),
      BizLine(
        label: L.demoBizInsurance,
        amount: 1800,
        cycle: BillingCycle.yearly,
      ),
      BizLine(label: L.demoBizCardFees, amount: 260, kind: CostKind.variable),
    ],
    products: [
      Product(
        name: L.demoBizSourdough,
        unitCost: 2.4,
        perMonth: 900,
        prices: [
          PricePoint(DateTime(2026, 1, 1), 7),
          PricePoint(DateTime(2026, 6, 1), 7.5),
          PricePoint(DateTime(2026, 11, 1), 8),
        ],
      ),
      Product(
        name: L.demoBizCroissant,
        unitCost: 1.1,
        perMonth: 1200,
        prices: [
          PricePoint(DateTime(2026, 1, 1), 3.5),
          PricePoint(DateTime(2026, 11, 1), 3.75),
        ],
      ),
    ],
    counts: [
      MonthCount(
        month: '2026-09',
        customers: 580,
        commissions: 10,
        commissionTotal: 450,
      ),
      MonthCount(
        month: '2026-10',
        customers: 610,
        commissions: 12,
        commissionTotal: 540,
      ),
      MonthCount(
        month: '2026-11',
        customers: 655,
        commissions: 15,
        commissionTotal: 690,
      ),
    ],
    options: [
      CompareOption(
        name: L.demoOptFlourA,
        topic: L.demoTopicFlour,
        cost: 180,
        cycle: BillingCycle.weekly,
        pros: L.demoOptFlourAPros,
        cons: L.demoOptFlourACons,
      ),
      CompareOption(
        name: L.demoOptFlourB,
        topic: L.demoTopicFlour,
        cost: 640,
        pros: L.demoOptFlourBPros,
        cons: L.demoOptFlourBCons,
      ),
      CompareOption(
        name: L.demoOptFlyers,
        topic: L.demoTopicAds,
        group: CompareGroup.marketing,
        cost: 120,
        pros: L.demoOptFlyersPros,
        cons: L.demoOptFlyersCons,
      ),
      CompareOption(
        name: L.demoOptSocialAds,
        topic: L.demoTopicAds,
        group: CompareGroup.marketing,
        cost: 25,
        cycle: BillingCycle.weekly,
        pros: L.demoOptSocialAdsPros,
        cons: L.demoOptSocialAdsCons,
      ),
    ],
  );
}

extension<T> on List<T> {
  T? lastWhereOrNull(bool Function(T) test) {
    for (var i = length - 1; i >= 0; i--) {
      if (test(this[i])) return this[i];
    }
    return null;
  }
}
