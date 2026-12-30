part of '../app.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  Kind kind = Kind.expense;
  bool events = false;
  @override
  Widget build(BuildContext context) {
    final t = context.tracker, p = context.colors;
    final all = t.book.entries.ofKind(kind);
    final selected = all.during(t.month).toList();
    final color = p.forKind(kind);
    final title = switch (kind) {
      Kind.expense => 'Total expenses',
      Kind.pay => 'Total payable',
      Kind.receive => 'Total receivable',
    };
    final header = const Text('Reports', style: Type.title);
    final months = [for (int i = 11; i >= 0; i--) monthOf(t.now, -i)];
    final values = List.filled(12, 0);
    final lookup = {for (final (i, m) in months.indexed) m: i};
    for (final e in all) {
      if (events) {
        for (final s in e.history) {
          final i = lookup[monthOf(s.date)];
          if (i != null) values[i] += s.amount;
        }
      } else {
        final i = lookup[monthOf(e.created)];
        if (i != null) values[i] += e.amount;
      }
    }
    return PageBody(refresh: true, [
      if (context.compact) ...[
        header,
        Space.small,
        const Align(alignment: Alignment.centerLeft, child: MonthButton()),
      ] else
        Row(
          children: [
            Expanded(child: header),
            const MonthButton(),
          ],
        ),
      Space.gap,
      KindTabs(
        kind,
        (value) => setState(() {
          kind = value!;
          events = false;
        }),
      ),
      Space.gap,
      Panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                TileIcon(kind.icon, color, size: 34, round: true),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: Type.label)),
                Text(shortMonth(t.month), style: context.caption),
              ],
            ),
            Space.small,
            Money(selected.total, size: 28),
            if (kind.debt) ...[
              Space.gap,
              Meter(
                selected.total == 0 ? 0 : selected.settled / selected.total,
                p.receive,
              ),
              Space.small,
              Pair(kind.done, money(selected.settled), color: p.receive),
              Pair('Pending', money(selected.pending), color: p.pay),
              Text(
                'Current balances for entries created in ${monthLabel(t.month)}.',
                style: context.caption,
              ),
            ] else ...[
              Space.small,
              Text(
                '${selected.length} expense${selected.length == 1 ? '' : 's'}',
                style: context.caption,
              ),
            ],
          ],
        ),
      ),
      Space.gap,
      ChartPanel(
        switch (kind) {
          Kind.expense => 'Spending trend',
          Kind.pay => 'Payable trend',
          Kind.receive => 'Receivable trend',
        },
        [
          if (kind.debt)
            Wrap(
              spacing: 8,
              children: [
                for (final f in [false, true])
                  ChoiceChip(
                    label: Text(f ? '${kind.event}s' : 'Original amounts'),
                    selected: events == f,
                    onSelected: (_) => setState(() => events = f),
                  ),
              ],
            ),
          Text(
            '${shortMonth(months.first)} – ${shortMonth(months.last)}',
            style: context.caption,
          ),
          Space.gap,
          TrendChart(months, values, color: events ? p.receive : color),
          Space.small,
          if (events)
            Text(
              'By ${kind.event.toLowerCase()} date, including older transactions.',
              style: context.caption,
            ),
        ],
      ),
      if (kind == Kind.expense) ...[Space.gap, CategoryReport(selected)],
      if (kind.debt && selected.isNotEmpty) ...[
        Space.gap,
        const SectionTitle('By person'),
        Space.small,
        Panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Pending balance', style: context.caption),
              for (final name in selected.map((e) => e.person).toSet())
                Pair(
                  name,
                  money(selected.where((e) => e.person == name).pending),
                ),
            ],
          ),
        ),
      ],
      if (selected.isEmpty && kind.debt)
        Empty(
          'No entries this month',
          'Choose a different month to review ${kind.tab.toLowerCase()} activity.',
          icon: kind.icon,
        ),
    ]);
  }
}

class ChartPanel extends StatelessWidget {
  const ChartPanel(this.title, this.children, {super.key});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Panel(
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [SectionTitle(title), Space.small, ...children],
    ),
  );
}

class TrendChart extends StatelessWidget {
  const TrendChart(this.months, this.values, {super.key, required this.color});
  final List<DateTime> months;
  final List<int> values;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final p = context.colors, t = context.tracker;
    final maxValue = values.reduce(math.max);
    final selected = months.indexOf(t.month);
    return Column(
      children: [
        SizedBox(
          height: 126,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [for (int i = 0; i < 4; i++) const Divider()],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final (i, m) in months.indexed)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: i == selected,
                        label: '${monthLabel(m)}, ${money(values[i])}',
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => t.selectMonth(m),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              widthFactor: .60,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                height: values[i] == 0
                                    ? 2
                                    : math.max(4, values[i] / maxValue * 124),
                                decoration: BoxDecoration(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(5),
                                  ),
                                  color: i == selected
                                      ? color
                                      : color.withValues(
                                          alpha: p.dark ? 0.35 : 0.25,
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        Space.small,
        Row(
          children: [
            for (final (i, m) in months.indexed)
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    DateFormat('MMMM').format(m)[0],
                    style: context.caption.copyWith(
                      color: i == selected ? color : p.muted,
                      fontWeight: i == selected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
        ),
        Space.small,
        Pair(
          monthLabel(t.month),
          money(selected < 0 ? 0 : values[selected]),
          color: color,
          strong: true,
        ),
      ],
    );
  }
}

class CategoryReport extends StatelessWidget {
  const CategoryReport(this.entries, {super.key});
  final List<Entry> entries;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final totals =
        [
            for (final c in Category.values)
              (c, entries.where((e) => e.category == c).total),
          ]
          ..removeWhere((pair) => pair.$2 == 0)
          ..sort((a, b) => b.$2.compareTo(a.$2));
    final total = entries.total;
    return ChartPanel('Spending by category', [
      if (total == 0)
        const Empty(
          'No expenses this month',
          'Choose another month to see a breakdown.',
          icon: LucideIcons.chartPie,
        )
      else ...[
        Space.gap,
        Center(
          child: SizedBox.square(
            dimension: 158,
            child: CustomPaint(
              painter: _Ring([
                for (final (cat, n) in totals) (p.category(cat), n / total),
              ]),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(26),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Top category', style: context.caption),
                        Text(totals.first.$1.label, style: Type.section),
                        Text(
                          percent(totals.first.$2 / total),
                          style: context.caption,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Space.gap,
        for (final (c, n) in totals)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.category(c),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(flex: 5, child: Text(c.label, style: Type.label)),
                const SizedBox(width: 5),
                Expanded(
                  flex: 2,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(percent(n / total), style: context.caption),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 4,
                  child: Money(n, size: 14, align: Alignment.centerRight),
                ),
              ],
            ),
          ),
      ],
    ]);
  }
}

class _Ring extends CustomPainter {
  const _Ring(this.data);
  final List<(Color, double)> data;
  @override
  void paint(Canvas canvas, Size size) {
    final circle = (Offset.zero & size).deflate(10);
    final brush = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 19;
    double start = -math.pi / 2;
    for (final (color, ratio) in data) {
      final arc = 2 * math.pi * ratio;
      final gap = data.length == 1 ? 0.0 : math.min(.038, arc * .18);
      canvas.drawArc(
        circle,
        start + gap / 2,
        arc - gap,
        false,
        brush..color = color,
      );
      start += arc;
    }
  }

  @override
  bool shouldRepaint(_Ring old) => old.data != data;
}
