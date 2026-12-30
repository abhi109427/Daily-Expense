part of '../app.dart';

class Panel extends StatelessWidget {
  const Panel(
    this.child, {
    super.key,
    this.padding = 16,
    this.onTap,
    this.color,
    this.radius,
  });
  final Widget child;
  final double padding;
  final VoidCallback? onTap;
  final Color? color;
  final BorderRadius? radius;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    return Material(
      shape: RoundedRectangleBorder(
        borderRadius: radius ?? Corners.card,
        side: BorderSide(color: color == null ? p.line : Colors.transparent),
      ),
      color: color ?? p.card,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: EdgeInsets.all(padding), child: child),
      ),
    );
  }
}

class PageBody extends StatelessWidget {
  const PageBody(
    this.children, {
    super.key,
    this.refresh = false,
    this.controller,
  });
  final List<Widget> children;
  final bool refresh;
  final ScrollController? controller;
  @override
  Widget build(BuildContext context) {
    final t = context.tracker;
    final body = ListView(
      controller: controller,
      primary: false,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(context.pad, 16, context.pad, 28),
      children: children,
    );
    return refresh
        ? RefreshIndicator(onRefresh: () => t.refresh(context), child: body)
        : body;
  }
}

class SubPage extends StatelessWidget {
  const SubPage(
    this.title,
    this.children, {
    super.key,
    this.actions,
    this.bottom,
  });
  final String title;
  final List<Widget> children;
  final List<Widget>? actions;
  final Widget? bottom;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: actions),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Column(
            children: [
              Expanded(child: PageBody(children)),
              if (bottom != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    context.pad,
                    10,
                    context.pad,
                    14,
                  ),
                  child: bottom!,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class Primary extends StatefulWidget {
  const Primary(
    this.text,
    this.onTap, {
    super.key,
    this.icon,
    this.danger = false,
  });
  final String text;
  final FutureOr<void> Function()? onTap;
  final IconData? icon;
  final bool danger;
  @override
  State<Primary> createState() => _PrimaryState();
}

class _PrimaryState extends State<Primary> {
  bool busy = false;
  Future<void> run() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await widget.onTap?.call();
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      style: widget.danger
          ? FilledButton.styleFrom(
              backgroundColor: context.colors.expense,
              foregroundColor: context.colors.card,
            )
          : null,
      onPressed: busy || widget.onTap == null ? null : run,
      child: busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 18),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    widget.text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      letterSpacing: .12,
                    ),
                  ),
                ),
              ],
            ),
    ),
  );
}

class Secondary extends StatelessWidget {
  const Secondary(this.text, this.action, {super.key});
  final String text;
  final VoidCallback action;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: OutlinedButton(
      onPressed: action,
      child: Text(text, textAlign: TextAlign.center),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.link, this.onTap});
  final String text;
  final String? link;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(text, style: Type.section)),
      if (link != null)
        TextButton(
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(48, 40),
          ),
          onPressed: onTap,
          child: Text(link!),
        ),
    ],
  );
}

class Field extends StatelessWidget {
  const Field(
    this.label,
    this.child, {
    super.key,
    this.error,
    this.required = false,
  });
  final String label;
  final Widget child;
  final String? error;
  final bool required;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text.rich(
        TextSpan(
          text: label,
          children: [
            if (required)
              TextSpan(
                text: ' *',
                style: TextStyle(color: context.colors.expense),
              ),
          ],
        ),
        style: Type.label,
      ),
      Space.small,
      child,
      if (error != null) ...[
        Space.small,
        Semantics(
          liveRegion: true,
          child: Text(
            error!,
            style: Type.small.copyWith(color: context.colors.expense),
          ),
        ),
      ],
    ],
  );
}

class AmountField extends StatelessWidget {
  const AmountField(
    this.controller, {
    super.key,
    this.error,
    this.onChanged,
    this.hint = '0.00',
  });
  final TextEditingController controller;
  final String? error;
  final ValueChanged<String>? onChanged;
  final String hint;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    style: Type.number,
    scrollPadding: const EdgeInsets.all(40),
    onChanged: onChanged,
    inputFormatters: [
      TextInputFormatter.withFunction(
        (old, next) => next.text.contains(',')
            ? next.copyWith(text: next.text.replaceAll(',', '.'))
            : next,
      ),
    ],
    decoration: InputDecoration(
      errorText: error,
      hintText: hint,
      hintStyle: Type.number.copyWith(
        color: context.colors.muted.withValues(alpha: .55),
      ),
      prefixText: '₹ ',
      prefixStyle: Type.number.copyWith(color: context.colors.accent),
    ),
  );
}

class TileIcon extends StatelessWidget {
  const TileIcon(
    this.icon,
    this.color, {
    super.key,
    this.size = 42,
    this.round = false,
  });
  final IconData icon;
  final Color color;
  final double size;
  final bool round;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: context.colors.tint(color),
      borderRadius: round ? BorderRadius.circular(size) : Corners.icon,
    ),
    child: Icon(icon, size: size * .5, color: color),
  );
}

class Avatar extends StatelessWidget {
  const Avatar(this.name, {super.key, this.size = 46});
  final String name;
  final double size;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s.characters.first)
        .join()
        .toUpperCase();
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: p.dark
          ? const Color(0xff20423F)
          : const Color(0xffD7EEE9),
      foregroundColor: p.accent,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: FittedBox(
          child: initials.isEmpty
              ? const Icon(LucideIcons.userRound)
              : Text(
                  initials,
                  style: Type.section.copyWith(fontSize: size * .36),
                ),
        ),
      ),
    );
  }
}

class Money extends StatelessWidget {
  const Money(
    this.value, {
    super.key,
    this.color,
    this.size = 18,
    this.prefix = '',
    this.align = Alignment.centerLeft,
  });
  final int value;
  final Color? color;
  final double size;
  final String prefix;
  final Alignment align;
  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: align,
    child: Text(
      '$prefix${money(value)}',
      style: Type.amount(size).copyWith(color: color),
    ),
  );
}

class KindTabs extends StatelessWidget {
  const KindTabs(
    this.value,
    this.onChanged, {
    super.key,
    this.all = false,
    this.singular = false,
  });
  final Kind? value;
  final ValueChanged<Kind?> onChanged;
  final bool all, singular;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final kinds = [if (all) null, ...Kind.values];
    final narrow = context.width / context.scale < (all ? 364 : 330);
    return LayoutBuilder(
      builder: (context, box) {
        final count = narrow ? (all ? 2 : 1) : kinds.length;
        return Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: p.dark ? p.line : const Color(0xffE9EEF0),
            borderRadius: Corners.field,
          ),
          child: Wrap(
            runSpacing: 3,
            children: [
              for (final k in kinds)
                SizedBox(
                  width:
                      (box.maxWidth - 8) *
                      (narrow
                          ? 1 / count
                          : all
                          ? (k == null
                                ? 0.16
                                : k == Kind.pay
                                ? 0.22
                                : .31)
                          : 1 / 3),
                  child: Semantics(
                    selected: k == value,
                    button: true,
                    child: Material(
                      color: k == value ? p.card : Colors.transparent,
                      borderRadius: Corners.icon,
                      elevation: k == value ? 1 : 0,
                      shadowColor: Colors.black26,
                      child: InkWell(
                        borderRadius: Corners.icon,
                        onTap: () => onChanged(k),
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(
                            vertical: 11,
                            horizontal: 1,
                          ),
                          child: Text(
                            k == null
                                ? 'All'
                                : singular
                                ? k.label
                                : k.tab,
                            textAlign: TextAlign.center,
                            style: Type.label.copyWith(
                              fontSize: 13,
                              color: k == value
                                  ? k == null
                                        ? p.accent
                                        : p.forKind(k)
                                  : p.muted,
                              fontWeight: k == value
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class Meter extends StatelessWidget {
  const Meter(this.ratio, this.color, {super.key, this.track});
  final double ratio;
  final Color color;
  final Color? track;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: Corners.icon,
    child: LinearProgressIndicator(
      value: ratio.clamp(0, 1),
      minHeight: 8,
      backgroundColor: track ?? context.colors.line,
      color: color,
      stopIndicatorRadius: 0,
    ),
  );
}

class Pair extends StatelessWidget {
  const Pair(
    this.label,
    this.value, {
    super.key,
    this.color,
    this.strong = false,
  });
  final String label, value;
  final Color? color;
  final bool strong;
  @override
  Widget build(BuildContext context) {
    final keyText = Text(
      label,
      style: Type.body.copyWith(color: context.colors.muted, fontSize: 14),
    );
    final val = Text(
      value,
      textAlign: context.compact ? TextAlign.start : TextAlign.end,
      style: Type.label.copyWith(
        color: color,
        fontWeight: strong ? FontWeight.w700 : FontWeight.w600,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: context.compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [keyText, val],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 4, child: keyText),
                const SizedBox(width: 10),
                Expanded(flex: 6, child: val),
              ],
            ),
    );
  }
}

class Empty extends StatelessWidget {
  const Empty(
    this.title,
    this.message, {
    super.key,
    this.icon = LucideIcons.receiptText,
    this.button,
    this.action,
  });
  final String title, message;
  final String? button;
  final VoidCallback? action;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 30),
    child: Column(
      children: [
        TileIcon(icon, context.colors.accent, size: 64, round: true),
        Space.gap,
        Text(title, style: Type.section, textAlign: TextAlign.center),
        Space.small,
        Text(
          message,
          textAlign: TextAlign.center,
          style: Type.body.copyWith(
            color: context.colors.muted,
            fontWeight: FontWeight.w400,
          ),
        ),
        if (button != null) ...[
          Space.gap,
          OutlinedButton(onPressed: action, child: Text(button!)),
        ],
      ],
    ),
  );
}

Future<T?> sheet<T>(BuildContext context, Widget content) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            context.pad,
            0,
            context.pad,
            context.pad + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: content,
        ),
      ),
    );

Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async =>
    (await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: Type.section),
        content: Text(message, style: Type.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              action,
              style: TextStyle(color: context.colors.expense),
            ),
          ),
        ],
      ),
    )) ??
    false;

class MonthButton extends StatelessWidget {
  const MonthButton({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.tracker;
    return Panel(
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            LucideIcons.calendarDays,
            size: 16,
            color: context.colors.accent,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              shortMonth(t.month),
              style: Type.label.copyWith(fontSize: 13),
            ),
          ),
          const SizedBox(width: 7),
          const Icon(LucideIcons.chevronDown, size: 15),
        ],
      ),
      padding: 12,
      radius: Corners.field,
      onTap: () => sheet(
        context,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Select month', style: Type.section),
            Space.gap,
            for (int i = 0; i < 12; i++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(monthLabel(monthOf(t.now, -i))),
                selected: t.month == monthOf(t.now, -i),
                trailing: t.month == monthOf(t.now, -i)
                    ? const Icon(LucideIcons.check)
                    : null,
                onTap: () {
                  t.selectMonth(monthOf(t.now, -i));
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }
}
