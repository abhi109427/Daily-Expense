part of '../app.dart';

class TransactionGroup extends StatelessWidget {
  const TransactionGroup(this.entries, {super.key});
  final List<Entry> entries;
  @override
  Widget build(BuildContext context) => Panel(
    padding: 0,
    Column(
      children: [
        for (final (i, e) in entries.indexed) ...[
          if (i > 0) const Divider(indent: 68, endIndent: 16),
          TransactionTile(e),
        ],
      ],
    ),
  );
}

class TransactionTile extends StatelessWidget {
  const TransactionTile(this.entry, {super.key});
  final Entry entry;
  @override
  Widget build(BuildContext context) {
    final e = entry, p = context.colors, t = context.tracker;
    final color = p.forKind(e.kind);
    final meta = '${e.category.label} · ${dateLabel(e.created, t.now)}';
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          e.title,
          style: Type.body.copyWith(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(meta, style: context.caption),
      ],
    );
    final amount = Money(
      e.amount,
      size: 15.5,
      color: color,
      prefix: e.kind.debt ? '' : '−',
      align: Alignment.centerRight,
    );
    final status = e.status;
    final kind = Text(
      e.kind.label,
      style: context.caption.copyWith(color: color),
    );
    final right = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        amount,
        const SizedBox(height: 4),
        if (status == null) kind else StatusBadge(status),
      ],
    );
    return InkWell(
      onTap: () => context.open(DetailsScreen(e.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            TileIcon(e.category.icon, p.category(e.category), size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: context.compact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        left,
                        Space.small,
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            amount,
                            kind,
                            if (status != null) StatusBadge(status),
                          ],
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: left),
                            const SizedBox(width: 6),
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: math.min(context.width * .33, 150),
                              ),
                              child: right,
                            ),
                          ],
                        ),
                        if (status != null) ...[
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(e.kind.icon, size: 13, color: color),
                              const SizedBox(width: 3),
                              kind,
                            ],
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});
  final Status status;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final color = status.complete ? p.receive : p.pay;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.tint(color),
        borderRadius: Corners.icon,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          status.label,
          style: Type.small.copyWith(
            color: color,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});
  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final input = TextEditingController();
  final scroll = ScrollController();
  Query? previous;
  int? searchRevision;
  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tracker = context.tracker;
    final next = tracker.query;
    if (previous != next || searchRevision != tracker.searchRevision) {
      if (previous != null &&
          (next.kind != previous?.kind ||
              searchRevision != tracker.searchRevision)) {
        input.clear();
      }
      searchRevision = tracker.searchRevision;
      previous = next;
      if (scroll.hasClients) scroll.jumpTo(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.colors, t = context.tracker, q = t.query;
    final entries = q.apply(t.book.entries, input.text);
    void update(Query value) => t.navigate(1, filter: value);
    void reset() {
      input.clear();
      update(const Query());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(context.pad, 18, context.pad, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Transactions', style: Type.title),
              Space.gap,
              Row(
                children: [
                  Expanded(
                    child: SearchInput(input, (_) {
                      setState(() {});
                      if (scroll.hasClients) scroll.jumpTo(0);
                    }),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filled(
                    tooltip: 'Filter and sort',
                    style: IconButton.styleFrom(
                      backgroundColor: q.advanced ? p.accent : p.card,
                      foregroundColor: q.advanced ? p.onAccent : p.ink,
                      side: BorderSide(color: q.advanced ? p.accent : p.line),
                      fixedSize: const Size(52, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: Corners.field,
                      ),
                    ),
                    icon: const Icon(LucideIcons.slidersHorizontal, size: 20),
                    onPressed: () async {
                      final value = await sheet<Query>(context, FilterSheet(q));
                      if (value != null && mounted) update(value);
                    },
                  ),
                ],
              ),
              Space.gap,
              KindTabs(q.kind, (v) => update(q.tab(v)), all: true),
              Space.small,
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => t.refresh(context),
            child: ListView.builder(
              controller: scroll,
              padding: EdgeInsets.fromLTRB(context.pad, 4, context.pad, 24),
              itemCount: entries.isEmpty ? 2 : entries.length + 1,
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (q.advanced)
                        Wrap(
                          spacing: 8,
                          children: [
                            if (q.start != null)
                              InputChip(
                                label: Text(
                                  '${DateFormat('d MMM y').format(q.start!)} – ${DateFormat('d MMM y').format(q.end!)}',
                                ),
                                onDeleted: () => update(
                                  Query(
                                    kind: q.kind,
                                    status: q.status,
                                    category: q.category,
                                    order: q.order,
                                  ),
                                ),
                              ),
                            if (q.category != null)
                              InputChip(
                                label: Text(q.category!.label),
                                onDeleted: () => update(
                                  Query(
                                    kind: q.kind,
                                    status: q.status,
                                    start: q.start,
                                    end: q.end,
                                    order: q.order,
                                  ),
                                ),
                              ),
                            if (q.status != null)
                              InputChip(
                                label: Text(q.status!.label),
                                onDeleted: () => update(
                                  Query(
                                    kind: q.kind,
                                    category: q.category,
                                    start: q.start,
                                    end: q.end,
                                    order: q.order,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            Text(
                              '${entries.length} ${input.text.trim().isEmpty ? 'transaction' : 'result'}${entries.length == 1 ? '' : 's'}',
                              style: context.caption,
                            ),
                            Text(q.order.label, style: context.caption),
                          ],
                        ),
                      ),
                    ],
                  );
                }
                if (entries.isEmpty) {
                  final empty = t.book.entries.isEmpty;
                  return Empty(
                    empty ? 'No transactions yet' : 'No matches found',
                    empty
                        ? 'Your expenses, payables and receivables will appear here.'
                        : 'Try a different name, amount or category, or clear your filters.',
                    icon: empty ? LucideIcons.receiptText : LucideIcons.search,
                    button: empty
                        ? 'Add transaction'
                        : 'Clear search and filters',
                    action: empty
                        ? () => context.open(const EditorScreen())
                        : reset,
                  );
                }
                final e = entries[index - 1];
                final first = index == 1, last = index == entries.length;
                return Material(
                  color: p.card,
                  borderRadius: BorderRadius.vertical(
                    top: first ? const Radius.circular(16) : Radius.zero,
                    bottom: last ? const Radius.circular(16) : Radius.zero,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      if (!first) const Divider(indent: 68, endIndent: 14),
                      TransactionTile(e),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class SearchInput extends StatelessWidget {
  const SearchInput(this.controller, this.onChanged, {super.key});
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    textInputAction: TextInputAction.search,
    onChanged: onChanged,
    decoration: InputDecoration(
      hintText: 'Search transactions',
      prefixIcon: const Icon(LucideIcons.search, size: 19),
      suffixIcon: controller.text.isEmpty
          ? null
          : IconButton(
              tooltip: 'Clear search',
              icon: const Icon(LucideIcons.x, size: 18),
              onPressed: () {
                controller.clear();
                onChanged('');
              },
            ),
    ),
  );
}

class FilterSheet extends StatefulWidget {
  const FilterSheet(this.initial, {super.key});
  final Query initial;
  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late Kind? kind = widget.initial.kind;
  late Category? category = widget.initial.category;
  late Status? status = widget.initial.status;
  late DateTime? start = widget.initial.start, end = widget.initial.end;
  late Order order = widget.initial.order;
  Widget choices<T>(
    String label,
    List<T> values,
    T? value,
    String Function(T) name,
    ValueChanged<T?> changed,
  ) => Field(
    label,
    Wrap(
      spacing: 7,
      runSpacing: 3,
      children: [
        for (final option in values)
          ChoiceChip(
            label: Text(name(option)),
            selected: value == option,
            showCheckmark: false,
            selectedColor: context.colors.tint(context.colors.accent),
            backgroundColor: context.colors.card,
            labelStyle: Type.small.copyWith(
              color: value == option
                  ? context.colors.accent
                  : context.colors.ink,
            ),
            side: BorderSide(
              color: value == option
                  ? context.colors.accent
                  : context.colors.line,
            ),
            onSelected: (selected) =>
                setState(() => changed(selected ? option : null)),
          ),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) {
    final t = context.tracker;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          'Filter and sort',
          link: 'Reset',
          onTap: () => Navigator.pop(context, const Query()),
        ),
        Space.gap,
        choices<Order>(
          'Sort by',
          Order.values,
          order,
          (o) => o.label,
          (v) => order = v ?? Order.newest,
        ),
        Space.gap,
        Field(
          'Date range',
          Row(
            children: [
              Expanded(
                child: Secondary(
                  start == null
                      ? 'All dates'
                      : '${DateFormat('d MMM y').format(start!)} – ${DateFormat('d MMM y').format(end!)}',
                  () async {
                    final dates = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(1900),
                      lastDate: t.now,
                      initialDateRange: start == null
                          ? null
                          : DateTimeRange(
                              start: start!,
                              end: end!.isAfter(t.now) ? t.now : end!,
                            ),
                    );
                    if (dates != null && mounted) {
                      setState(() {
                        start = dates.start;
                        end = dates.end;
                      });
                    }
                  },
                ),
              ),
              if (start != null)
                IconButton(
                  tooltip: 'Clear dates',
                  onPressed: () => setState(() {
                    start = null;
                    end = null;
                  }),
                  icon: const Icon(LucideIcons.x),
                ),
            ],
          ),
        ),
        Space.gap,
        choices<Kind>('Transaction type', Kind.values, kind, (k) => k.tab, (v) {
          kind = v;
          if (!Query.statusesFor(v).contains(status)) status = null;
        }),
        Space.gap,
        choices<Category>(
          'Category',
          Category.values,
          category,
          (v) => v.label,
          (v) => category = v,
        ),
        Space.gap,
        if (kind != Kind.expense)
          choices<Status>(
            'Settlement status',
            Query.statusesFor(kind),
            status,
            (v) => v.label,
            (v) => status = v,
          ),
        Space.block,
        Primary(
          'Apply filters',
          () => Navigator.pop(
            context,
            Query(
              kind: kind,
              category: category,
              status: status,
              start: start,
              end: end,
              order: order,
            ),
          ),
        ),
      ],
    );
  }
}
