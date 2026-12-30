part of '../app.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, this.original});
  final Entry? original;
  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  Entry? get old => widget.original;
  late Kind kind = old?.kind ?? Kind.expense;
  late Category? category = old?.category;
  late final amount = TextEditingController(
    text: old == null ? '' : decimal(old!.amount),
  );
  late final person = TextEditingController(text: old?.person);
  late final description = TextEditingController(text: old?.description);
  String? amountError, personError, categoryError, descriptionError;
  final amountKey = GlobalKey(),
      personKey = GlobalKey(),
      categoryKey = GlobalKey(),
      descriptionKey = GlobalKey();
  @override
  void dispose() {
    amount.dispose();
    person.dispose();
    description.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final t = context.tracker;
    final original = old;
    if (original != null && original.kind.debt) {
      final current = t.book.entries
          .where((e) => e.id == original.id)
          .firstOrNull;
      if (!identical(current, original)) {
        feedback(
          context,
          'This transaction changed. Reopen it before editing.',
        );
        return;
      }
    }
    final n = parseAmount(amount.text);
    setState(() {
      amountError = n == null
          ? 'Enter a positive amount with up to two decimal places.'
          : n < (old?.settled ?? 0)
          ? 'Amount must cover the ${money(old!.settled)} already settled.'
          : null;
      personError = kind.debt && person.text.trim().isEmpty
          ? 'Enter the person’s name.'
          : null;
      categoryError = category == null ? 'Choose a category.' : null;
      descriptionError =
          category == Category.other && description.text.trim().isEmpty
          ? 'Describe the reason for this transaction.'
          : null;
    });
    final target = amountError != null
        ? amountKey
        : personError != null
        ? personKey
        : categoryError != null
        ? categoryKey
        : descriptionError != null
        ? descriptionKey
        : null;
    if (target != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (target.currentContext != null) {
          Scrollable.ensureVisible(
            target.currentContext!,
            alignment: .3,
            duration: const Duration(milliseconds: 180),
          );
        }
      });
      return;
    }
    final now = t.now;
    final e = Entry(
      id: old?.id ?? now.microsecondsSinceEpoch.toString(),
      kind: kind,
      category: category!,
      created: old?.created ?? now,
      amount: n!,
      person: kind.debt ? person.text.trim() : '',
      description: description.text.trim(),
      history: old?.history ?? const [],
    );
    if (await t.commit(
          context,
          data: t.book.put(e, now),
          success: old == null ? 'Transaction saved' : 'Transaction updated',
        ) &&
        mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fixed = old != null && old!.history.isNotEmpty;
    final other = category == Category.other;
    return SubPage(
      old == null ? 'New transaction' : 'Edit transaction',
      [
        if (fixed)
          Text(
            '${kind.label} · Type is fixed after a settlement.',
            style: context.caption,
          )
        else
          KindTabs(
            kind,
            (v) => setState(() {
              kind = v!;
              personError = null;
            }),
            singular: true,
          ),
        Space.gap,
        Field(
          'Amount',
          AmountField(
            amount,
            error: amountError,
            onChanged: (_) {
              if (amountError != null) setState(() => amountError = null);
            },
          ),
          key: amountKey,
        ),
        if (kind.debt) ...[
          Space.gap,
          Field(
            'Person’s name',
            TextField(
              controller: person,
              maxLength: 60,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) {
                if (personError != null) setState(() => personError = null);
              },
              decoration: InputDecoration(
                hintText: kind.outgoing ? 'Who do you owe?' : 'Who owes you?',
                counterText: '',
                errorText: personError,
              ),
            ),
            key: personKey,
            required: true,
          ),
        ],
        Space.gap,
        Field(
          'Category',
          CategoryGrid(
            selected: category,
            onTap: (v) => setState(() {
              category = v;
              categoryError = null;
              descriptionError = null;
            }),
          ),
          key: categoryKey,
          error: categoryError,
        ),
        Space.gap,
        Field(
          other ? 'Description' : 'Description (optional)',
          TextField(
            controller: description,
            textCapitalization: TextCapitalization.sentences,
            maxLength: 160,
            minLines: 1,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (descriptionError != null) {
                setState(() => descriptionError = null);
              }
            },
            decoration: InputDecoration(
              errorText: descriptionError,
              counterText: '',
              hintText: other ? 'What was this for?' : 'Add a short note',
            ),
          ),
          key: descriptionKey,
          required: other,
        ),
        Space.gap,
        Row(
          children: [
            Icon(LucideIcons.clock3, size: 16, color: context.colors.muted),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                old == null
                    ? 'Date and time are recorded when you save.'
                    : dateTimeLabel(old!.created),
                style: context.caption,
              ),
            ),
          ],
        ),
      ],
      bottom: Primary(old == null ? 'SAVE TRANSACTION' : 'SAVE CHANGES', save),
    );
  }
}

class CategoryGrid extends StatelessWidget {
  const CategoryGrid({super.key, required this.selected, required this.onTap});
  final Category? selected;
  final ValueChanged<Category> onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return LayoutBuilder(
      builder: (context, box) {
        final cols = box.maxWidth / context.scale >= 319
            ? 3
            : box.maxWidth / context.scale >= 220
            ? 2
            : 1;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in Category.values)
              SizedBox(
                width: (box.maxWidth - (cols - 1) * 8) / cols,
                child: Semantics(
                  selected: c == selected,
                  button: true,
                  child: Material(
                    color: c == selected ? p.tint(p.accent) : p.card,
                    shape: RoundedRectangleBorder(
                      borderRadius: Corners.field,
                      side: BorderSide(
                        color: c == selected ? p.accent : p.line,
                        width: c == selected ? 1.6 : 1,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: Corners.field,
                      onTap: () => onTap(c),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 11,
                          horizontal: 3,
                        ),
                        child: Column(
                          children: [
                            Icon(
                              c.icon,
                              size: 21,
                              color: c == selected ? p.accent : p.category(c),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              c.label,
                              textAlign: TextAlign.center,
                              style: Type.small.copyWith(
                                color: c == selected ? p.accent : p.ink,
                                fontWeight: c == selected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
