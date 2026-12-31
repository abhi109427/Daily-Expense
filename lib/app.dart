import 'dart:isolate';
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'data/device.dart';
import 'data/ledger.dart';
import 'design/tokens.dart';

part 'design/components.dart';
part 'screens/home.dart';
part 'screens/transactions.dart';
part 'screens/editor.dart';
part 'screens/details.dart';
part 'screens/reports.dart';
part 'screens/profile.dart';
part 'screens/access.dart';

class Tracker extends ChangeNotifier {
  Tracker({Device? device, DateTime Function()? clock})
    : device = device ?? Device(),
      clock = clock ?? DateTime.now;
  final Device device;
  final DateTime Function() clock;
  DateTime get now => clock();
  Ledger book = const Ledger();
  Preferences prefs = const Preferences();
  bool loading = true, failed = false, locked = false, saving = false;
  int index = 0;
  Query query = const Query();
  int searchRevision = 0;
  DateTime? _month;
  DateTime get month => _month ?? monthOf(now);
  void selectMonth(DateTime date) {
    _month = monthOf(date) == monthOf(now) ? null : monthOf(date);
    notifyListeners();
  }

  void navigate(int i, {Query? filter}) {
    // Explicit dashboard links and restored ledgers start a fresh search.
    if (filter != null && i != index) searchRevision++;
    index = i;
    if (filter != null) query = filter;
    notifyListeners();
  }

  void setLock(bool value) {
    locked = value;
    notifyListeners();
  }

  Future<void> start() async {
    loading = true;
    failed = false;
    notifyListeners();
    try {
      final state = await device.load(now);
      book = state.book;
      prefs = state.prefs;
      locked = prefs.pin != null;
    } catch (_) {
      failed = true;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> refresh(BuildContext context) async {
    if (saving) return;
    final before = book;
    try {
      final state = await device.load(now);
      if (!saving && identical(book, before)) {
        book = state.book;
        notifyListeners();
      }
    } catch (_) {
      if (context.mounted) {
        feedback(context, 'Couldn’t refresh. Pull down to retry.');
      }
    }
  }

  Future<bool> commit(
    BuildContext context, {
    Ledger? data,
    Preferences? settings,
    String? success,
  }) async {
    if (saving) return false;
    saving = true;
    final next = (book: data ?? book, prefs: settings ?? prefs);
    try {
      await device.save(next);
      book = next.book;
      prefs = next.prefs;
      notifyListeners();
      if (context.mounted && success != null) feedback(context, success);
      return true;
    } catch (_) {
      if (context.mounted) {
        feedback(
          context,
          'Couldn’t save changes. Check your storage and retry.',
        );
      }
      return false;
    } finally {
      saving = false;
    }
  }
}

class _Scope extends InheritedNotifier<Tracker> {
  const _Scope(Tracker tracker, Widget child)
    : super(notifier: tracker, child: child);
}

extension Tracking on BuildContext {
  Tracker get tracker =>
      dependOnInheritedWidgetOfExactType<_Scope>()!.notifier!;
  Future<T?> open<T>(Widget page) =>
      Navigator.of(this).push<T>(MaterialPageRoute(builder: (_) => page));
}

void feedback(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
}

class ExpenseApp extends StatefulWidget {
  const ExpenseApp({super.key, required this.tracker, this.preview});
  final Tracker tracker;
  final Widget? preview;
  @override
  State<ExpenseApp> createState() => _ExpenseAppState();
}

class _ExpenseAppState extends State<ExpenseApp> with WidgetsBindingObserver {
  DateTime? paused;
  DateTime? _calendarMonth;
  Timer? _monthTimer;

  void _watchMonth() {
    _monthTimer?.cancel();
    final now = t.now, month = monthOf(now);
    if (_calendarMonth != null && _calendarMonth != month) {
      t.selectMonth(month);
    }
    _calendarMonth = month;
    final untilNextMonth = monthOf(now, 1).difference(now);
    // Web timers are limited to signed 32-bit millisecond delays.
    _monthTimer = Timer(
      kIsWeb && untilNextMonth > const Duration(days: 24)
          ? const Duration(days: 24)
          : untilNextMonth,
      _watchMonth,
    );
  }

  Tracker get t => widget.tracker;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _watchMonth();
    if (t.loading) t.start();
  }

  @override
  void dispose() {
    _monthTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && t.prefs.pin != null && !t.locked) {
      paused = t.now;
      if (t.prefs.delay == 0) t.setLock(true);
    }
    if (state == AppLifecycleState.resumed) {
      if (paused != null &&
          t.prefs.pin != null &&
          t.now.difference(paused!).inSeconds >= t.prefs.delay) {
        t.setLock(true);
      }
      paused = null;
      _watchMonth();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) => _Scope(
    t,
    ListenableBuilder(
      listenable: t,
      builder: (context, _) => MaterialApp(
        title: 'Daily Expense Tracker',
        debugShowCheckedModeBanner: false,
        theme: themeFor(false),
        darkTheme: themeFor(true),
        themeMode: t.prefs.theme,
        builder: (context, child) => Stack(
          fit: StackFit.expand,
          children: [
            Offstage(
              offstage: t.locked,
              child: ExcludeFocus(excluding: t.locked, child: child!),
            ),
            if (t.locked)
              Overlay.wrap(
                child: PinScreen(
                  unlock: true,
                  onVerified: () => t.setLock(false),
                ),
              ),
          ],
        ),
        home:
            widget.preview ??
            (t.loading
                ? const SplashScreen()
                : t.failed
                ? ResultScreen(
                    error: true,
                    title: 'Couldn’t open your data',
                    message:
                        'Make sure the device is unlocked and try again. Your saved file hasn’t been changed.',
                    button: 'Try again',
                    action: t.start,
                  )
                : t.book.name.isEmpty
                ? const WelcomeScreen()
                : const Shell()),
      ),
    ),
  );
}

class Shell extends StatelessWidget {
  const Shell({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.tracker;
    final p = context.colors;
    final current = monthOf(t.now);
    bool needsBudget() =>
        !t.locked &&
        t.book.budget(current) == 0 &&
        t.prefs.deferredBudgetMonth != monthKey(current);
    if (ModalRoute.isCurrentOf(context) == true && needsBudget()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted ||
            ModalRoute.of(context)?.isCurrent != true ||
            !needsBudget()) {
          return;
        }
        showDialog<void>(
          context: context,
          useRootNavigator: false,
          barrierDismissible: false,
          builder: (context) {
            final month = monthOf(context.tracker.now);
            return BudgetScreen(
              key: ValueKey(month),
              month: month,
              setup: true,
            );
          },
        );
      });
    }
    return PopScope(
      canPop: t.index == 0,
      onPopInvokedWithResult: (pop, _) {
        if (!pop) t.navigate(0);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: IndexedStack(
                index: t.index,
                children: const [
                  HomeScreen(),
                  TransactionsScreen(),
                  SizedBox.shrink(),
                  ReportsScreen(),
                  ProfileScreen(),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            color: p.card,
            border: Border(top: BorderSide(color: p.line)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
              child: Row(
                children: [
                  for (final (i, label, icon) in [
                    (0, 'Home', LucideIcons.house),
                    (1, 'Transactions', LucideIcons.arrowLeftRight),
                    (2, 'Add', LucideIcons.plus),
                    (3, 'Reports', LucideIcons.chartNoAxesColumn),
                    (4, 'Profile', LucideIcons.userRound),
                  ])
                    Expanded(
                      flex: i == 1 ? 12 : 10,
                      child: Semantics(
                        selected: i == t.index,
                        button: true,
                        label: label,
                        excludeSemantics: true,
                        child: Tooltip(
                          message: label,
                          child: InkWell(
                            borderRadius: Corners.field,
                            onTap: () => i == 2
                                ? context.open(const EditorScreen())
                                : t.navigate(i),
                            child: i == 2
                                ? Center(
                                    heightFactor: 1,
                                    child: Container(
                                      height: 52,
                                      width: 52,
                                      decoration: BoxDecoration(
                                        color: p.accent,
                                        borderRadius: Corners.card,
                                        boxShadow: Elevation.floating,
                                      ),
                                      child: Icon(
                                        icon,
                                        size: 28,
                                        color: p.onAccent,
                                      ),
                                    ),
                                  )
                                : ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minHeight: 52,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          icon,
                                          size: 22,
                                          color: i == t.index
                                              ? p.accent
                                              : p.muted,
                                        ),
                                        const SizedBox(height: 5),
                                        FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            label,
                                            style: Type.small.copyWith(
                                              fontSize: 11.5,
                                              color: i == t.index
                                                  ? p.accent
                                                  : p.muted,
                                              fontWeight: i == t.index
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                            ),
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}
