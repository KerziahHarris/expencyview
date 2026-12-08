part of 'tour.dart';

// ---------------------------------------------------------------------------
// Business setup: the same look and building blocks as the budget tour,
// with suggested lines that change with the kind of business.
// ---------------------------------------------------------------------------

/// Opens the business setup. [fromWelcome]: step 1 offers "Back to the 3
/// choices" (the result is [tourChangeChoice] then).
Future<String?> startBusinessTour(
  BuildContext context,
  ExpenseStore store, {
  bool fromWelcome = false,
}) => Navigator.of(context).push<String>(
  MaterialPageRoute<String>(
    fullscreenDialog: true,
    builder: (_) => BusinessTour(store: store, fromWelcome: fromWelcome),
  ),
);

enum _BizStep {
  comfort(Icons.accessibility_new),
  about(Icons.storefront_outlined),
  style(Icons.payments_outlined),
  sell(Icons.sell_outlined),
  space(Icons.home_work_outlined),
  supplies(Icons.inventory_2_outlined),
  running(Icons.settings_outlined),
  selling(Icons.campaign_outlined),
  customers(Icons.people_alt_outlined),
  done(Icons.check_circle_outline);

  const _BizStep(this.icon);
  final IconData icon;

  String get title => switch (this) {
    comfort => L.stepComfortTitle,
    about => L.bizStepAboutTitle,
    style => L.bizStepStyleTitle,
    sell => L.bizStepSellTitle,
    space => L.bizStepSpaceTitle,
    supplies => L.bizStepSuppliesTitle,
    running => L.bizStepRunningTitle,
    selling => L.bizStepSellingTitle,
    customers => L.bizStepCustTitle,
    done => L.stepDoneTitle,
  };

  String subtitle(BizStyle s) => switch (this) {
    comfort => L.stepComfortSubtitle,
    about => L.bizStepAboutSubtitle,
    style => L.bizStepStyleSubtitle,
    sell => s == BizStyle.jobs ? L.bizStepSellJobs : L.bizStepSellProducts,
    space => L.bizStepSpaceSubtitle,
    supplies => L.bizStepSuppliesSubtitle,
    running => L.bizStepRunningSubtitle,
    selling => L.bizStepSellingSubtitle,
    customers => L.bizStepCustSubtitle,
    done => L.bizStepDoneSubtitle,
  };

  String get short => switch (this) {
    comfort => L.stepComfortShort,
    about => L.bizStepAboutShort,
    style => L.bizStepStyleShort,
    sell => L.bizStepSellShort,
    space => L.bizStepSpaceShort,
    supplies => L.bizStepSuppliesShort,
    running => L.bizStepRunningShort,
    selling => L.bizStepSellingShort,
    customers => L.bizStepCustShort,
    done => L.stepDoneShort,
  };

  bool get isMoneyOut =>
      this == space || this == supplies || this == running || this == selling;

  CostKind get kind =>
      this == space || this == running ? CostKind.fixed : CostKind.variable;
}

/// One product row in the setup: name and price, plus cost and monthly
/// sales for sell-products businesses.
class _ProdRow {
  _ProdRow([this.product])
    : name = TextEditingController(text: product?.name ?? ''),
      price = TextEditingController(
        text: product?.currentPrice == null ? '' : _fmt(product!.currentPrice!),
      ),
      cost = TextEditingController(
        text: (product?.unitCost ?? 0) == 0 ? '' : _fmt(product!.unitCost),
      ),
      sold = TextEditingController(
        text: (product?.perMonth ?? 0) == 0 ? '' : '${product!.perMonth}',
      );

  Product? product;
  final TextEditingController name, price, cost, sold;

  void dispose() {
    name.dispose();
    price.dispose();
    cost.dispose();
    sold.dispose();
  }
}

String _bizTypeLabel(BizType t) => switch (t) {
  BizType.shop => L.bizTypeShop,
  BizType.services => L.bizTypeServices,
  BizType.online => L.bizTypeOnline,
  BizType.sales => L.bizTypeSales,
  BizType.other => L.bizTypeOther,
};

String _bizTypeSub(BizType t) => switch (t) {
  BizType.shop => L.bizTypeShopSub,
  BizType.services => L.bizTypeServicesSub,
  BizType.online => L.bizTypeOnlineSub,
  BizType.sales => L.bizTypeSalesSub,
  BizType.other => L.bizTypeOtherSub,
};

IconData _bizTypeIcon(BizType t) => switch (t) {
  BizType.shop => Icons.storefront_outlined,
  BizType.services => Icons.handyman_outlined,
  BizType.online => Icons.language_rounded,
  BizType.sales => Icons.handshake_outlined,
  BizType.other => Icons.category_outlined,
};

/// "Customers this month" in the words that fit the business.
String bizCustomersLabel(BizType t) => switch (t) {
  BizType.services => L.custServices,
  BizType.online => L.custOnline,
  BizType.sales => L.custSales,
  _ => L.custShop,
};

/// Everything the setup edits, loaded from the store and saved per step.
class _BizData {
  _BizData(this.store) {
    final b = store.business;
    name = TextEditingController(text: b.name);
    type = b.type;
    style = b.style;
    _buildLines();
    final month = monthKey(DateTime.now());
    final m = b.counts.where((c) => c.month == month).firstOrNull;
    customers = TextEditingController(
      text: m == null || m.customers == 0 ? '' : '${m.customers}',
    );
    for (final step in _BizStep.values.where((s) => s.isMoneyOut)) {
      others[step] = [
        for (final l in b.costs)
          if (l.tourKey == '${step.name}.other' ||
              l.tourKey == _legacyOther[step])
            _Custom(name: l.label, value: l.amount)..cycle = l.cycle,
      ];
    }
    products.addAll(b.products.map(_ProdRow.new));
  }

  /// Older setups saved "other" costs as fixed/variable only.
  static const _legacyOther = {
    _BizStep.running: 'fixed.other',
    _BizStep.supplies: 'var.other',
  };

  final ExpenseStore store;
  late final TextEditingController name;
  late BizType type;
  late BizStyle style;
  final Map<_BizStep, List<_Line>> lines = {};
  final Map<_BizStep, List<_Custom>> others = {};
  late final TextEditingController customers;
  final List<_ProdRow> products = [];

  List<TourItem> _items(_BizStep s) => switch (s) {
    _BizStep.space => _bizSpaceItems(),
    _BizStep.supplies => _bizSupplyItems(type),
    _BizStep.running => _bizRunningItems(),
    _BizStep.selling => _bizSellingItems(type),
    _ => const [],
  };

  /// Suggested lines for [type], keeping anything already typed in.
  void _buildLines() {
    final typed = {
      for (final l in lines.values.expand((x) => x))
        if (l.amount.text.isNotEmpty) l.item.key: l.amount.text,
    };
    for (final l in lines.values.expand((x) => x)) {
      l.dispose();
    }
    final saved = store.business.costs;
    for (final step in _BizStep.values.where((s) => s.isMoneyOut)) {
      lines[step] = [
        for (final item in _items(step))
          _Line(
            item,
            value: saved
                .where((l) => l.tourKey == item.key)
                .map((l) => l.perMonth)
                .firstOrNull,
          ),
      ];
      for (final l in lines[step]!) {
        final t = typed[l.item.key];
        if (t != null) l.amount.text = t;
      }
    }
  }

  void setType(BizType t) {
    if (t == type) return;
    type = t;
    _buildLines();
  }

  /// Replaces this step's tour lines with what was entered; lines added on
  /// the business page itself are left alone.
  void saveCosts(_BizStep step) {
    final target = store.business.costs;
    final keys = {for (final l in lines[step]!) l.item.key};
    final other = '${step.name}.other';
    target.removeWhere(
      (l) =>
          keys.contains(l.tourKey) ||
          l.tourKey == other ||
          (l.tourKey != null && l.tourKey == _legacyOther[step]),
    );
    for (final l in lines[step]!) {
      final monthly = l.monthly;
      if (monthly == null || monthly <= 0) continue;
      target.add(
        BizLine(
          label: l.item.label,
          amount: l.item.yearly ? monthly * 12 : monthly,
          cycle: l.item.yearly ? BillingCycle.yearly : BillingCycle.monthly,
          kind: step.kind,
          tourKey: l.item.key,
        ),
      );
    }
    for (final r in others[step]!) {
      final v = _parse(r.amount.text);
      final n = r.name.text.trim();
      if (n.isEmpty || v == null || v <= 0) continue;
      target.add(
        BizLine(
          label: n,
          amount: v,
          cycle: r.cycle,
          kind: step.kind,
          tourKey: other,
        ),
      );
    }
    store.updateBusiness();
  }

  void saveAbout() {
    store.business
      ..name = name.text.trim()
      ..type = type;
    store.updateBusiness();
  }

  void saveStyle() {
    store.business.style = style;
    store.updateBusiness();
  }

  void saveCustomers() {
    final c = int.tryParse(customers.text.trim()) ?? 0;
    final b = store.business;
    final month = monthKey(DateTime.now());
    if (c == 0) {
      final m = b.counts.where((m) => m.month == month).firstOrNull;
      if (m != null) m.customers = 0;
    } else {
      b.countFor(month).customers = c;
    }
    store.updateBusiness();
  }

  void saveProducts() {
    final b = store.business;
    final kept = <Product>{};
    for (final row in products) {
      final n = row.name.text.trim();
      final price = _parse(row.price.text);
      if (n.isEmpty || price == null || price < 0) continue;
      var p = row.product;
      if (p == null) {
        p = Product(name: n, prices: [PricePoint(DateTime.now(), price)]);
        b.products.add(p);
        row.product = p;
      }
      p.name = n;
      if (price != p.currentPrice) p.setPrice(DateTime.now(), price);
      if (style == BizStyle.products) {
        p
          ..unitCost = _parse(row.cost.text) ?? 0
          ..perMonth = int.tryParse(row.sold.text.trim()) ?? 0;
      }
      kept.add(p);
    }
    // Rows removed in the setup remove that product.
    b.products.removeWhere((p) => !kept.contains(p));
    store.updateBusiness();
  }

  void dispose() {
    name.dispose();
    for (final l in lines.values.expand((x) => x)) {
      l.dispose();
    }
    for (final r in others.values.expand((x) => x)) {
      r.dispose();
    }
    for (final r in products) {
      r.dispose();
    }
    customers.dispose();
  }
}

class BusinessTour extends StatefulWidget {
  const BusinessTour({
    super.key,
    required this.store,
    this.fromWelcome = false,
  });

  final ExpenseStore store;
  final bool fromWelcome;

  @override
  State<BusinessTour> createState() => _BusinessTourState();
}

class _BusinessTourState extends State<BusinessTour> {
  late final _BizData _data = _BizData(widget.store);
  int _step = 0;

  /// Business-only users never see the budget tour, so they get its
  /// "Make it comfortable" step here.
  /// The customers step only applies to sell-products businesses.
  List<_BizStep> get _steps => [
    if (widget.store.mode == AppMode.business) _BizStep.comfort,
    for (final s in _BizStep.values)
      if (s != _BizStep.comfort &&
          (s != _BizStep.customers || _data.style == BizStyle.products))
        s,
  ];

  _BizStep get _current => _steps[_step];

  @override
  void dispose() {
    _data.dispose();
    super.dispose();
  }

  void _save() {
    final step = _current;
    switch (step) {
      case _BizStep.comfort || _BizStep.done:
        break;
      case _BizStep.about:
        _data.saveAbout();
      case _BizStep.style:
        _data.saveStyle();
      case _BizStep.sell:
        _data.saveProducts();
      case _BizStep.customers:
        _data.saveCustomers();
      case _BizStep.space ||
          _BizStep.supplies ||
          _BizStep.running ||
          _BizStep.selling:
        _data.saveCosts(step);
    }
  }

  void _next({bool save = true}) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (save) _save();
    if (_current == _BizStep.done) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _step++);
  }

  void _back() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_step > 0) setState(() => _step--);
  }

  Future<void> _exit() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(L.leaveTourQ),
        content: Text(L.leaveTourBody.replaceAll(L.editBudget, L.editSetup)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(L.keepGoing),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(L.leave),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDone = _current == _BizStep.done;
    return _TourFrame(
      title: L.businessSetup,
      step: _step,
      steps: _steps.length,
      header: _StepHeader(
        icon: _current.icon,
        title: _current.title,
        subtitle: _current.subtitle(_data.style),
      ),
      showHowTo: _current.isMoneyOut,
      bodyKey: ValueKey(_current),
      body: _body(),
      nextLabel: isDone ? L.finish : L.nextStep(_steps[_step + 1].short),
      isDone: isDone,
      onNext: _next,
      onBack: _back,
      onSkip: () => _next(save: false),
      // First-time users: X goes back to the 3 choices instead of leaving.
      onExit: widget.fromWelcome
          ? () => Navigator.of(context).pop(tourChangeChoice)
          : _exit,
      exitTooltip: widget.fromWelcome ? L.backToChoices : null,
      onChangeChoice: widget.fromWelcome
          ? () => Navigator.of(context).pop(tourChangeChoice)
          : null,
    );
  }

  List<Widget> _body() => switch (_current) {
    _BizStep.comfort => [
      TextSizeControl(store: widget.store),
      const SizedBox(height: 14),
      ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) => AppearanceSwitch(store: widget.store),
      ),
      const SizedBox(height: 14),
      Text(
        L.changeInAccessibility,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: context.colors.muted),
      ),
    ],
    _BizStep.about => _aboutStep(),
    _BizStep.style => _styleStep(),
    _BizStep.sell => _sellStep(),
    _BizStep.customers => _customersStep(),
    _BizStep.done => _doneStep(),
    final step => [
      _Card(
        title: step.title,
        subtitle: step == _BizStep.space || step == _BizStep.running
            ? L.costTypeHelp
            : null,
        children: [for (final l in _data.lines[step]!) _row(l)],
      ),
      _customCard(
        L.otherCosts,
        _data.others[step]!,
        L.addCost,
        namePlaceholder: L.egCost,
      ),
    ],
  };

  /// A big tappable choice with a radio mark (business type, style).
  Widget _choice({
    required Key key,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? c.expenseBlue.withValues(alpha: 0.18) : c.row,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          key: key,
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(icon, color: c.text),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(fontSize: 13, color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? c.expenseBlue : c.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _styleStep() => [
    _Card(
      title: L.bizStyleQ,
      children: [
        _choice(
          key: const Key('biz-style-jobs'),
          icon: Icons.event_note_outlined,
          title: L.styleJobs,
          subtitle: L.styleJobsSub,
          selected: _data.style == BizStyle.jobs,
          onTap: () => setState(() => _data.style = BizStyle.jobs),
        ),
        _choice(
          key: const Key('biz-style-products'),
          icon: Icons.bakery_dining_outlined,
          title: L.styleProducts,
          subtitle: L.styleProductsSub,
          selected: _data.style == BizStyle.products,
          onTap: () => setState(() => _data.style = BizStyle.products),
        ),
        Text(
          L.styleNote,
          style: TextStyle(fontSize: 13, color: context.colors.muted),
        ),
      ],
    ),
  ];

  Widget _field(
    TextEditingController ctrl,
    String label,
    Key key, {
    bool money = true,
  }) => TextField(
    key: key,
    controller: ctrl,
    keyboardType: money
        ? const TextInputType.numberWithOptions(decimal: true)
        : TextInputType.number,
    inputFormatters: [
      money
          ? FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
          : FilteringTextInputFormatter.digitsOnly,
    ],
    decoration: InputDecoration(
      isDense: true,
      labelText: label,
      prefixText: money ? '\$ ' : null,
      border: const OutlineInputBorder(),
    ),
  );

  List<Widget> _sellStep() {
    final c = context.colors;
    final sells = _data.style == BizStyle.products;
    return [
      _Card(
        title: L.productsTitle,
        subtitle: sells ? null : L.pricesHint,
        children: [
          for (final (i, row) in _data.products.indexed)
            Container(
              key: ObjectKey(row),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
              decoration: BoxDecoration(
                color: c.row,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          key: Key('prod-$i-name'),
                          controller: row.name,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            isDense: true,
                            labelText: L.productName,
                            hintText: L.egProduct,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _field(row.price, L.price, Key('prod-$i-price')),
                        if (sells) ...[
                          const SizedBox(height: 8),
                          _field(row.cost, L.unitCost, Key('prod-$i-cost')),
                          const SizedBox(height: 8),
                          _field(
                            row.sold,
                            L.soldPerMonth,
                            Key('prod-$i-sold'),
                            money: false,
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: L.remove,
                    onPressed: () => setState(() {
                      _data.products.remove(row);
                      row.dispose();
                    }),
                    icon: Icon(Icons.close, size: 20, color: c.muted),
                  ),
                ],
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const Key('biz-tour-add-price'),
              onPressed: () => setState(() => _data.products.add(_ProdRow())),
              icon: const Icon(Icons.add, size: 18),
              label: Text(L.addProduct),
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _aboutStep() {
    final c = context.colors;
    return [
      _Card(
        title: L.bizName,
        children: [
          TextField(
            key: const Key('biz-tour-name'),
            controller: _data.name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: L.yourBusiness,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            L.bizTourNameText,
            style: TextStyle(fontSize: 13, color: c.muted),
          ),
        ],
      ),
      _Card(
        title: L.bizTypeQ,
        children: [
          for (final t in BizType.values)
            _choice(
              key: Key('biz-type-${t.name}'),
              icon: _bizTypeIcon(t),
              title: _bizTypeLabel(t),
              subtitle: _bizTypeSub(t),
              selected: _data.type == t,
              onTap: () => setState(() => _data.setType(t)),
            ),
        ],
      ),
    ];
  }

  Widget _countRow(String label, TextEditingController ctrl, Key key) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(fontSize: 16, color: c.text)),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 120,
            child: TextField(
              key: key,
              controller: ctrl,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.right,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                isDense: true,
                border: OutlineInputBorder(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _customersStep() => [
    _Card(
      title: L.thisMonthLabel(monthYear(DateTime.now())),
      subtitle: L.bizTourCustText,
      children: [
        _countRow(
          bizCustomersLabel(_data.type),
          _data.customers,
          const Key('biz-tour-customers'),
        ),
      ],
    ),
  ];

  List<Widget> _doneStep() {
    final b = widget.store.business;
    final c = context.colors;
    if (b.isJobs) {
      final prices = [
        for (final p in b.products)
          if ((p.currentPrice ?? 0) > 0) p.currentPrice!,
      ];
      final avg = prices.isEmpty
          ? null
          : prices.reduce((a, b) => a + b) / prices.length;
      return [
        SummaryCard(
          title: L.bizMoneyOutMonth,
          amount: b.monthlyCosts,
          color: c.expenseBlue,
          large: true,
        ),
        _Card(
          title: L.productsTitle,
          children: [
            if (b.products.isEmpty)
              Text(L.nothingAddedYet, style: TextStyle(color: c.muted)),
            for (final p in b.products)
              _summaryRow(p.name, p.currentPrice ?? 0, null),
            if (avg != null && b.monthlyCosts > 0)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  L.jobsToBreakEven((b.monthlyCosts / avg).ceil()),
                  style: TextStyle(color: c.textSecondary),
                ),
              ),
          ],
        ),
        Text(
          L.calendarHint,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: c.muted),
        ),
      ];
    }
    final ratio = b.costToRevenuePercent;
    final profit = b.profit;
    return [
      SummaryCard(
        title: profit < 0 ? L.bizLoss : L.bizProfit,
        amount: profit.abs(),
        color: profit < 0 ? c.negative : c.savingsGreen,
        large: true,
        subtitle: b.monthlyRevenue > 0
            ? L.marginLabel(b.marginPercent.round())
            : null,
      ),
      _Card(
        title: L.bizEachMonth,
        children: [
          _summaryRow(L.bizRevenue, b.monthlyRevenue, null),
          _summaryRow(L.fixedCosts, b.fixedCosts, null),
          _summaryRow(L.variableCosts, b.variableCosts, null),
          Divider(color: c.cardBorder),
          _summaryRow(
            profit < 0 ? L.bizLoss : L.bizProfit,
            profit.abs(),
            null,
            bold: true,
          ),
          if (ratio != null && ratio <= 100)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                L.keepPer100((100 - ratio).round()),
                style: TextStyle(color: c.textSecondary),
              ),
            ),
          if (b.breakEvenCustomers != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                L.breakEven(b.breakEvenCustomers!),
                style: TextStyle(color: c.textSecondary),
              ),
            ),
        ],
      ),
      Text(
        L.bizEstimateNote,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, color: c.muted),
      ),
    ];
  }

  // Same building blocks as the budget tour.
  Widget _row(_Line l) => _AmountRow(
    key: ValueKey(l.item.key),
    line: l,
    onChanged: () => setState(() {}),
  );

  Widget _summaryRow(
    String label,
    double amount,
    String? note, {
    bool bold = false,
  }) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: c.text,
                fontWeight: bold ? FontWeight.w700 : FontWeight.normal,
              ),
            ),
          ),
          Text(
            money(amount.roundToDouble()),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
        ],
      ),
    );
  }

  Widget _customCard(
    String title,
    List<_Custom> rows,
    String addLabel, {
    String? namePlaceholder,
  }) => _Card(
    title: title,
    children: [
      for (final (i, r) in rows.indexed)
        _CustomRow(
          key: ObjectKey(r),
          row: r,
          withCycle: true,
          namePlaceholder: namePlaceholder,
          id: '$title-$i',
          onRemove: () => setState(() {
            rows.remove(r);
            r.dispose();
          }),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => setState(() => rows.add(_Custom())),
          icon: const Icon(Icons.add, size: 18),
          label: Text(addLabel),
        ),
      ),
    ],
  );
}
