part of '../app.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.tracker;
    final now = t.now;
    final greeting = now.hour < 12
        ? 'Good morning'
        : now.hour < 17
        ? 'Good afternoon'
        : 'Good evening';
    final book = t.book;
    final month = t.month;
    final entries = book.entries.during(month);
    final profile = InkWell(
      borderRadius: Corners.card,
      onTap: () => t.navigate(4),
      child: Row(
        children: [
          Avatar(book.name),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$greeting,',
                  style: context.caption.copyWith(fontSize: 13),
                ),
                Text(
                  book.name.split(' ').first,
                  style: Type.title.copyWith(fontSize: 24),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return PageBody(refresh: true, [
      if (context.compact) ...[
        profile,
        Space.small,
        const Align(alignment: Alignment.centerLeft, child: MonthButton()),
      ] else
        Row(
          children: [
            Expanded(child: profile),
            const SizedBox(width: 8),
            const MonthButton(),
          ],
        ),
      const SizedBox(height: 20),
      BudgetCard(book.monthlyBudget(month)),
      Space.block,
      const SectionTitle('Monthly summary'),
      const SizedBox(height: 12),
      LayoutBuilder(
        builder: (context, box) {
          final cols = box.maxWidth / context.scale >= 302 ? 3 : 1;
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final k in Kind.values)
                SizedBox(
                  width: (box.maxWidth - 10 * (cols - 1)) / cols,
                  child: SummaryCard(
                    k,
                    k.debt
                        ? entries.ofKind(k).pending
                        : entries.ofKind(k).total,
                    compact: cols == 1,
                    onTap: () {
                      t.navigate(
                        1,
                        filter: Query(
                          kind: k,
                          start: month,
                          end: DateTime(month.year, month.month + 1, 0),
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
      const SizedBox(height: 16),
      SectionTitle(
        'Recent transactions',
        link: 'View all',
        onTap: () => t.navigate(1, filter: const Query()),
      ),
      Space.small,
      if (book.entries.isEmpty)
        Panel(
          Empty(
            'No transactions yet',
            'Add an expense or keep track of money you owe or expect.',
            button: 'Add transaction',
            action: () => context.open(const EditorScreen()),
          ),
        )
      else
        TransactionGroup(book.entries.take(5).toList()),
    ]);
  }
}

class BudgetCard extends StatelessWidget {
  const BudgetCard(this.summary, {super.key});
  final MonthlyBudget summary;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final budget = summary.initial, spent = summary.expenses;
    final used = summary.used, left = summary.available;
    const soft = Color(0xffCCE3E1);
    const white = Colors.white;
    final track = left < 0 ? const Color(0xffFFB0A4) : p.mint;
    final detail = Type.small.copyWith(color: soft, fontSize: 13);
    return Semantics(
      button: true,
      hint: 'Edit monthly budget',
      child: Panel(
        padding: 0,
        radius: Corners.hero,
        color: p.hero,
        onTap: () => context.open(BudgetScreen(month: context.tracker.month)),
        CustomPaint(
          painter: const _Contours(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(LucideIcons.wallet, size: 18, color: soft),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        budget == 0 ? 'Monthly budget' : 'Available budget',
                        style: Type.label.copyWith(color: soft),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: white.withValues(alpha: .13),
                      ),
                      child: const Icon(
                        LucideIcons.pencil,
                        size: 15,
                        color: white,
                      ),
                    ),
                  ],
                ),
                if (budget == 0) ...[
                  Space.small,
                  Text(
                    'Set a budget',
                    style: Type.title.copyWith(color: white),
                  ),
                  Space.small,
                  Text('${money(spent)} spent this month', style: detail),
                ] else ...[
                  const SizedBox(height: 3),
                  Money(left, size: 30, color: left < 0 ? track : white),
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 5,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: money(spent),
                              style: detail.copyWith(
                                color: white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextSpan(text: ' total expenses', style: detail),
                          ],
                        ),
                      ),
                      Text(
                        '${percent(used)} used',
                        style: detail.copyWith(
                          color: track,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Meter(used, track, track: white.withValues(alpha: .19)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Contours extends CustomPainter {
  const _Contours();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0x217DE3CB)
      ..strokeWidth = 1.0;
    final w = size.width;
    for (int i = 0; i < 13; i++) {
      final dy = i * 7.0;
      canvas.drawPath(
        Path()
          ..moveTo(w * .37 + dy, -16)
          ..cubicTo(
            w * .65 + dy,
            -12,
            w * .65 + dy * .6,
            98 - dy * .65,
            w + 14,
            96 - dy,
          ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Contours old) => false;
}

class SummaryCard extends StatelessWidget {
  const SummaryCard(
    this.kind,
    this.amount, {
    super.key,
    required this.onTap,
    this.compact = false,
  });
  final Kind kind;
  final int amount;
  final VoidCallback onTap;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final color = context.colors.forKind(kind);
    final icon = TileIcon(kind.icon, color, size: 33, round: true);
    final label = Text(kind.tab, style: Type.label.copyWith(fontSize: 13));
    final value = Money(amount, color: color, size: 18);
    final note = Text(switch (kind) {
      Kind.expense => 'Spent',
      Kind.pay => 'You owe',
      Kind.receive => 'Owed to you',
    }, style: context.caption);
    return Panel(
      padding: 13,
      onTap: onTap,
      compact
          ? Row(
              children: [
                icon,
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [label, note],
                  ),
                ),
                Flexible(child: value),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                icon,
                const SizedBox(height: 10),
                label,
                const SizedBox(height: 4),
                value,
                const SizedBox(height: 3),
                note,
              ],
            ),
    );
  }
}

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key, required this.month, this.setup = false});
  final bool setup;
  final DateTime month;
  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  final input = TextEditingController();
  String? error;
  bool ready = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!ready) {
      final initial = context.tracker.book.budget(widget.month);
      if (initial > 0) input.text = decimal(initial);
      ready = true;
    }
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tracker;
    final amount = parseAmount(input.text);
    final summary = t.book.monthlyBudget(widget.month, initial: amount);
    final over = summary.available < 0;
    final field = AmountField(
      input,
      error: error,
      onChanged: (_) => setState(() => error = null),
    );
    Future<void> save({bool later = false}) async {
      if (t.saving || ModalRoute.of(context)?.isCurrent != true) return;
      final value = parseAmount(input.text);
      if (widget.setup &&
          (monthOf(t.now) != widget.month || t.book.budget(widget.month) > 0)) {
        Navigator.pop(context);
        return;
      }
      if (!later && value == null) {
        setState(
          () =>
              error = 'Enter a positive amount with up to two decimal places.',
        );
        return;
      }
      final saved = await t.commit(
        context,
        data: later ? null : t.book.setBudget(widget.month, value!),
        settings: later
            ? t.prefs.copy(deferredBudgetMonth: monthKey(widget.month))
            : null,
        success: later ? null : 'Monthly budget saved',
      );
      if (!context.mounted) return;
      if (saved && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context);
      } else if (widget.setup) {
        setState(() => error = 'Couldn’t save. Check storage and retry.');
      }
    }

    if (widget.setup) {
      return PopScope(
        canPop: false,
        child: AlertDialog(
          scrollable: true,
          title: Text(monthLabel(widget.month), style: Type.section),
          content: Field('Starting monthly budget', field),
          actions: [
            TextButton(
              onPressed: () => save(later: true),
              child: const Text('Later'),
            ),
            FilledButton(onPressed: save, child: const Text('Save budget')),
          ],
        ),
      );
    }
    return SubPage('Monthly budget', [
      Text(monthLabel(widget.month), style: Type.title),
      Space.small,
      Text(
        'Start with this month’s budget. Payments reduce it and collections increase it. Expenses are separate.',
        style: Type.body.copyWith(color: context.colors.muted),
      ),
      Space.block,
      Field('Budget amount', field),
      Space.block,
      Panel(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Pair('Expenses', money(summary.expenses)),
            if (amount != null) ...[
              Pair(
                'Available budget',
                money(summary.available),
                color: over ? context.colors.expense : context.colors.receive,
              ),
              Space.small,
              Meter(
                summary.used,
                over ? context.colors.expense : context.colors.accent,
              ),
            ],
          ],
        ),
      ),
    ], bottom: Primary('Save budget', save));
  }
}
