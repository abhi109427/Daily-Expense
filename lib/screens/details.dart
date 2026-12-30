part of '../app.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final t = context.tracker, p = context.colors;
    final e = t.book.entries.where((v) => v.id == id).firstOrNull;
    if (e == null) return const SizedBox.shrink();
    final kind = e.kind, color = p.forKind(kind);
    final history = e.history.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return SubPage(
      'Transaction details',
      [
        Center(
          child: TileIcon(
            e.category.icon,
            p.category(e.category),
            size: 58,
            round: true,
          ),
        ),
        Space.small,
        Text(
          kind.label,
          textAlign: TextAlign.center,
          style: Type.label.copyWith(color: color),
        ),
        Space.small,
        Money(e.amount, size: 30, align: Alignment.center),
        if (kind.debt) ...[Space.small, Center(child: StatusBadge(e.status!))],
        Space.block,
        Panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (kind.debt) Pair('Person', e.person),
              Pair('Category', e.category.label),
              Pair(
                'Description',
                e.description.isEmpty ? 'None' : e.description,
              ),
              Pair('Created', dateTimeLabel(e.created)),
              if (!kind.debt) Pair('Status', 'Recorded', color: p.receive),
            ],
          ),
        ),
        if (kind.debt) ...[
          Space.block,
          SectionTitle('${kind.event} progress'),
          Space.small,
          SettlementSummary(e),
          Space.block,
          SectionTitle('${kind.event} history'),
          Space.small,
          Panel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (history.isEmpty)
                  Text(
                    'No ${kind.event.toLowerCase()}s yet.',
                    style: context.caption,
                  ),
                for (final (i, s) in history.indexed) ...[
                  if (i > 0) const Divider(),
                  InkWell(
                    onTap: () => context.open(SettlementScreen(e, editing: s)),
                    child: Pair(
                      DateFormat('d MMM yyyy').format(s.date),
                      money(s.amount),
                      color: p.receive,
                    ),
                  ),
                  if (s.note.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(s.note, style: context.caption),
                    ),
                ],
              ],
            ),
          ),
        ],
        Space.gap,
        TextButton.icon(
          onPressed: () async {
            final ok = await confirm(
              context,
              title: 'Delete transaction?',
              message:
                  '${e.title} for ${money(e.amount)}${history.isEmpty ? '' : ' and its entire settlement history'} will be permanently deleted.',
              action: 'Delete',
            );
            if (ok &&
                context.mounted &&
                await t.commit(
                  context,
                  data: t.book.without(id),
                  success: 'Transaction deleted',
                ) &&
                context.mounted) {
              Navigator.pop(context);
            }
          },
          style: TextButton.styleFrom(foregroundColor: p.expense),
          icon: const Icon(LucideIcons.trash2, size: 17),
          label: const Text('Delete transaction'),
        ),
      ],
      actions: [
        IconButton(
          tooltip: 'Edit',
          icon: const Icon(LucideIcons.pencil, size: 19),
          onPressed: () => context.open(EditorScreen(original: e)),
        ),
      ],
      bottom: e.pending > 0
          ? Primary(
              'Record ${kind.event.toLowerCase()}',
              () => context.open(SettlementScreen(e)),
            )
          : null,
    );
  }
}

class SettlementSummary extends StatelessWidget {
  const SettlementSummary(this.e, {super.key});
  final Entry e;
  @override
  Widget build(BuildContext context) {
    final p = context.colors, k = e.kind;
    return Panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Pair('Original amount', money(e.amount)),
          Pair(
            'Total ${k.done.toLowerCase()}',
            money(e.settled),
            color: p.receive,
          ),
          Pair(
            'Remaining',
            money(e.pending),
            color: e.pending == 0 ? p.receive : p.pay,
            strong: true,
          ),
          Space.small,
          Meter(e.settled / e.amount, p.receive),
          Space.small,
          Text(
            '${percent(e.settled / e.amount)} ${k.done.toLowerCase()}',
            style: context.caption,
          ),
        ],
      ),
    );
  }
}

class SettlementScreen extends StatefulWidget {
  const SettlementScreen(this.entry, {super.key, this.editing});
  final Settlement? editing;
  final Entry entry;
  @override
  State<SettlementScreen> createState() => _SettlementScreenState();
}

class _SettlementScreenState extends State<SettlementScreen> {
  final amount = TextEditingController(), note = TextEditingController();
  DateTime? chosen;
  String? error;

  @override
  void initState() {
    super.initState();
    final item = widget.editing;
    if (item != null) {
      amount.text = decimal(item.amount);
      note.text = item.note;
      chosen = item.date;
    }
  }

  @override
  void dispose() {
    amount.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tracker;
    Entry? currentEntry() => t.book.entries
        .where(
          (v) =>
              v.id == widget.entry.id &&
              v.kind == widget.entry.kind &&
              v.kind.debt,
        )
        .firstOrNull;
    final e = currentEntry() ?? widget.entry;
    final event = e.kind.event;
    final item = widget.editing;
    final action = item == null ? 'Record' : 'Edit';
    final date = chosen ?? dayOf(t.now);
    return SubPage(
      '$action ${event.toLowerCase()}',
      [
        Text(e.person, style: Type.title),
        Space.gap,
        SettlementSummary(e),
        Space.gap,
        SectionTitle(
          '$event amount',
          link: 'Use full balance',
          onTap: () => setState(() {
            amount.text = decimal(e.pending + (item?.amount ?? 0));
            error = null;
          }),
        ),
        Space.small,
        AmountField(
          amount,
          error: error,
          onChanged: (_) {
            if (error != null) setState(() => error = null);
          },
        ),
        Space.gap,
        Field(
          '$event date',
          Panel(
            Row(
              children: [
                Icon(
                  LucideIcons.calendarDays,
                  size: 20,
                  color: context.colors.accent,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    DateFormat('d MMMM yyyy').format(date),
                    style: Type.body,
                  ),
                ),
                const Icon(LucideIcons.chevronDown, size: 17),
              ],
            ),
            radius: Corners.field,
            onTap: () async {
              final value = await showDatePicker(
                context: context,
                firstDate: dayOf(e.created),
                lastDate: t.now,
                initialDate: date,
              );
              if (value != null && mounted) setState(() => chosen = value);
            },
          ),
        ),
        Space.gap,
        Field(
          'Note (optional)',
          TextField(
            controller: note,
            maxLength: 160,
            decoration: const InputDecoration(
              counterText: '',
              hintText: 'Add a short note',
            ),
          ),
        ),
      ],
      actions: item == null
          ? null
          : [
              TextButton(
                onPressed: () async {
                  final ok = await confirm(
                    context,
                    title: 'Reverse ${event.toLowerCase()}?',
                    message:
                        'Remove this ${money(item.amount)} ${event.toLowerCase()} from the balance and history?',
                    action: 'Reverse',
                  );
                  if (!ok || !context.mounted) return;
                  final current = currentEntry();
                  if (current == null || !current.history.contains(item)) {
                    feedback(context, 'This transaction changed. Reopen it.');
                    return;
                  }
                  final now = t.now;
                  final next = current.revise(item, null, now);
                  if (await t.commit(
                        context,
                        data: t.book.put(next, now),
                        success: '$event reversed',
                      ) &&
                      context.mounted &&
                      ModalRoute.of(context)?.isCurrent == true) {
                    Navigator.pop(context);
                  }
                },
                child: const Text('Reverse'),
              ),
            ],
      bottom: Primary(
        item == null ? 'RECORD ${event.toUpperCase()}' : 'SAVE CHANGES',
        () async {
          if (ModalRoute.of(context)?.isCurrent != true || t.saving) return;
          // A save can finish between the last build and this tap.
          final current = currentEntry();
          if (current == null ||
              (item == null
                  ? current.pending == 0
                  : !current.history.contains(item))) {
            feedback(context, 'This transaction is no longer open.');
            return;
          }
          final n = parseAmount(amount.text);
          final limit = current.pending + (item?.amount ?? 0);
          if (n == null || n > limit) {
            setState(
              () => error = n == null
                  ? 'Enter a positive amount with up to two decimal places.'
                  : 'Enter ${money(limit)} or less.',
            );
            return;
          }
          final now = t.now;
          final when = (item?.date ?? now).copyWith(
            year: date.year,
            month: date.month,
            day: date.day,
          );
          final change = Settlement(n, when, note.text.trim());
          final next = item == null
              ? current.record(change, now)
              : current.revise(item, change, now);
          if (await t.commit(
                context,
                data: t.book.put(next, now),
                success: item != null
                    ? '$event updated'
                    : next.pending == 0
                    ? 'Fully settled'
                    : '$event recorded · ${money(next.pending)} remaining',
              ) &&
              context.mounted &&
              ModalRoute.of(context)?.isCurrent == true) {
            Navigator.pop(context);
          }
        },
      ),
    );
  }
}
