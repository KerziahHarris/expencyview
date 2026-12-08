/// Business Compare tab (takes the Estimated Budget's place for business
/// users): weigh supply and marketing options by cost, pros and cons.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'business.dart';
import 'business_page.dart' show BizCard, parseAmount;
import 'editors.dart';
import 'models.dart';
import 'store.dart';
import 'strings.dart';
import 'theme.dart';

class ComparePage extends StatefulWidget {
  const ComparePage({super.key, required this.store});

  final ExpenseStore store;

  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  CompareGroup _group = CompareGroup.supplies;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final store = widget.store;
    final options =
        store.business.options.where((o) => o.group == _group).toList()
          ..sort((a, b) => a.perMonth.compareTo(b.perMonth));
    // One container per thing being compared ("Flour", "Ink"...).
    final topics = <String, List<CompareOption>>{};
    for (final o in options) {
      final t = o.topic.trim().isEmpty ? L.topicOther : o.topic.trim();
      topics.putIfAbsent(t, () => []).add(o);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Text(
          L.compareTitle,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: c.text,
          ),
        ),
        const SizedBox(height: 4),
        Text(L.compareIntro, style: TextStyle(color: c.textSecondary)),
        const SizedBox(height: 12),
        SegmentedButton<CompareGroup>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: CompareGroup.supplies,
              icon: const Icon(Icons.inventory_2_outlined),
              label: Text(L.groupSupplies),
            ),
            ButtonSegment(
              value: CompareGroup.marketing,
              icon: const Icon(Icons.campaign_outlined),
              label: Text(L.groupMarketing),
            ),
          ],
          selected: {_group},
          onSelectionChanged: (s) => setState(() => _group = s.first),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const Key('compare-add'),
          onPressed: () => editOption(context, store, group: _group),
          icon: const Icon(Icons.add),
          label: Text(L.addOption),
        ),
        const SizedBox(height: 12),
        if (options.length < 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              L.compareEmpty,
              style: TextStyle(color: c.textSecondary),
            ),
          ),
        for (final MapEntry(key: topic, value: list) in topics.entries) ...[
          BizCard(
            key: Key('compare-topic-$topic'),
            title: topic,
            accent: _group == CompareGroup.supplies
                ? c.expenseBlue
                : c.subscriptionPurple,
            onAdd: () => editOption(
              context,
              store,
              group: _group,
              topic: topic == L.topicOther ? '' : topic,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final o in list) ...[
                  _OptionCard(
                    option: o,
                    isLowest: list.length > 1 && o.perMonth == list.first.perMonth,
                    extra: list.length < 2 ? 0 : o.perMonth - list.first.perMonth,
                    onTap: () => editOption(context, store, option: o),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
        Text(
          L.compareNote,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: c.muted),
        ),
      ],
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.option,
    required this.isLowest,
    required this.extra,
    required this.onTap,
  });

  final CompareOption option;
  final bool isLowest;

  /// Monthly cost above the cheapest option (0 for the cheapest).
  final double extra;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget points(String title, List<String> items, IconData icon, Color col) =>
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$title (${items.length})',
                style: TextStyle(fontWeight: FontWeight.w700, color: c.text),
              ),
              for (final t in items)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, size: 16, color: col),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          t,
                          style: TextStyle(fontSize: 14, color: c.text),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
    return Material(
      color: c.row,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      option.name,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    money(option.perMonth),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                ],
              ),
              if (isLowest)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: c.savingsGreen.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        L.lowestCost,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
                    ),
                ),
              const SizedBox(height: 4),
              Text(
                L.monthAndYear(
                  money(option.perMonth),
                  money((option.perMonth * 12).roundToDouble()),
                ),
                style: TextStyle(color: c.textSecondary),
              ),
              if (extra > 0)
                Text(
                  L.moreThanLowest(money(extra)),
                  style: TextStyle(color: c.negative),
                ),
              if (option.proList.isNotEmpty || option.conList.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    points(
                      L.pros,
                      option.proList,
                      Icons.add_circle_outline,
                      c.savingsGreen,
                    ),
                    const SizedBox(width: 12),
                    points(
                      L.cons,
                      option.conList,
                      Icons.remove_circle_outline,
                      c.negative,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Adds an option to [group], or edits [option].
Future<void> editOption(
  BuildContext context,
  ExpenseStore store, {
  CompareOption? option,
  CompareGroup group = CompareGroup.supplies,
  String topic = '',
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: context.colors.pill,
  builder: (_) =>
      _OptionEditor(store: store, option: option, group: group, topic: topic),
);

class _OptionEditor extends StatefulWidget {
  const _OptionEditor({
    required this.store,
    this.option,
    required this.group,
    this.topic = '',
  });

  final ExpenseStore store;
  final CompareOption? option;
  final CompareGroup group;
  final String topic;

  @override
  State<_OptionEditor> createState() => _OptionEditorState();
}

class _OptionEditorState extends State<_OptionEditor> {
  late final _name = TextEditingController(text: widget.option?.name ?? '');
  late final _cost = TextEditingController(
    text: widget.option == null
        ? ''
        : (widget.option!.cost == widget.option!.cost.roundToDouble()
              ? widget.option!.cost.toStringAsFixed(0)
              : widget.option!.cost.toStringAsFixed(2)),
  );
  late final _topic = TextEditingController(
    text: widget.option?.topic ?? widget.topic,
  );
  late final _pros = TextEditingController(text: widget.option?.pros ?? '');
  late final _cons = TextEditingController(text: widget.option?.cons ?? '');
  late BillingCycle _cycle = widget.option?.cycle ?? BillingCycle.monthly;
  late CompareGroup _group = widget.option?.group ?? widget.group;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _topic.dispose();
    _cost.dispose();
    _pros.dispose();
    _cons.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final cost = parseAmount(_cost.text);
    if (name.isEmpty || cost == null || cost < 0) {
      setState(() => _error = L.enterNameAmount);
      return;
    }
    final o = widget.option ?? CompareOption(name: name);
    o
      ..name = name
      ..cost = cost
      ..cycle = _cycle
      ..group = _group
      ..topic = _topic.text.trim()
      ..pros = _pros.text.trim()
      ..cons = _cons.text.trim();
    if (widget.option == null) widget.store.business.options.add(o);
    widget.store.updateBusiness();
    Navigator.pop(context);
  }

  /// Topics already in use, to pick with one tap.
  List<String> get _topics => {
    for (final o in widget.store.business.options)
      if (o.topic.trim().isNotEmpty) o.topic.trim(),
  }.toList();

  @override
  Widget build(BuildContext context) {
    final isNew = widget.option == null;
    return SheetFrame(
      title: isNew ? L.addOption : L.editOption,
      onSave: _save,
      onDelete: isNew
          ? null
          : () {
              widget.store.business.options.remove(widget.option);
              widget.store.updateBusiness();
              Navigator.pop(context);
            },
      children: [
        SegmentedButton<CompareGroup>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: CompareGroup.supplies,
              label: Text(L.groupSupplies),
            ),
            ButtonSegment(
              value: CompareGroup.marketing,
              label: Text(L.groupMarketing),
            ),
          ],
          selected: {_group},
          onSelectionChanged: (s) => setState(() => _group = s.first),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('option-topic'),
          controller: _topic,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: L.whatComparing,
            hintText: L.egTopic,
          ),
        ),
        if (_topics.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in _topics)
                ChoiceChip(
                  label: Text(t),
                  selected: _topic.text.trim() == t,
                  onSelected: (_) => setState(() => _topic.text = t),
                ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        TextField(
          key: const Key('option-name'),
          controller: _name,
          autofocus: isNew,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: L.optionName),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('option-cost'),
                controller: _cost,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                decoration: InputDecoration(
                  labelText: L.cost,
                  prefixText: '\$ ',
                  errorText: _error,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<BillingCycle>(
                isExpanded: true,
                initialValue: _cycle,
                decoration: InputDecoration(labelText: L.howOften),
                items: [
                  for (final c in BillingCycle.values)
                    DropdownMenuItem(value: c, child: Text(c.label)),
                ],
                onChanged: (v) => setState(() => _cycle = v ?? _cycle),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _pros,
          minLines: 2,
          maxLines: 5,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: L.prosHint),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _cons,
          minLines: 2,
          maxLines: 5,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: L.consHint),
        ),
      ],
    );
  }
}
