import 'package:daily_expense_tracker/app.dart';
import 'package:daily_expense_tracker/data/device.dart';
import 'package:daily_expense_tracker/data/ledger.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'fixture.dart';

void main() {
  final dec = DateTime(2026, 12, 31);
  final jan = DateTime(2027, 1, 1);
  final initial = const Ledger(name: 'Test').setBudget(dec, 200000);
  Entry debt(Kind kind) => Entry(
    id: kind.name,
    kind: kind,
    person: 'Sam',
    created: dec,
    category: Category.food,
    amount: kind == Kind.pay ? 50000 : 100000,
  );

  final bill = debt(Kind.pay), loan = debt(Kind.receive);
  final paid = bill.record(Settlement(50000, dec, ''), dec);
  final received = loan.record(Settlement(100000, dec, ''), dec);

  test('Pending debts have no effect and each completion counts once', () {
    expect(initial.monthlyBudget(dec).available, 200000);
    final pending = initial.put(bill, dec).put(loan, dec);
    expect(pending.monthlyBudget(dec).available, 200000);
    expect(pending.put(paid, dec).monthlyBudget(dec).available, 150000);
    expect(pending.put(received, dec).monthlyBudget(dec).available, 300000);
    final both = pending.put(paid, dec).put(received, dec);
    final reloaded = Ledger.restore(both.export(), jan);
    final summary = reloaded
        .put(paid, jan)
        .put(received, jan)
        .monthlyBudget(dec);
    expect(summary.paid, 50000);
    expect(summary.received, 100000);
    expect(summary.expenses, 0);
    expect(summary.available, 250000);
    expect(reloaded.without(paid.id).monthlyBudget(dec).available, 300000);
    expect(reloaded.without(received.id).monthlyBudget(dec).available, 150000);
    expect(reloaded.budget(jan), 0);
  });

  for (final entry in [paid, received]) {
    final sign = entry.kind == Kind.pay ? -1 : 1;
    test(
      '${entry.kind} correction, date change and reversal recalculate both months',
      () {
        final data = initial.setBudget(jan, 300000).put(entry, jan);
        final item = entry.history.single;
        final changed = entry.revise(
          item,
          Settlement(12345, dec, 'Corrected'),
          jan,
        );
        final edited = data.put(changed, jan);
        expect(edited.monthlyBudget(dec).available, 200000 + sign * 12345);
        final moved = changed.revise(
          changed.history.single,
          Settlement(12345, jan, ''),
          jan,
        );
        final reassigned = edited.put(moved, jan);
        expect(reassigned.monthlyBudget(dec).available, 200000);
        expect(reassigned.monthlyBudget(jan).available, 300000 + sign * 12345);
        final reversed = entry.revise(item, null, jan);
        expect(reversed.status, Status.pending);
        expect(data.put(reversed, jan).monthlyBudget(dec).available, 200000);
        expect(data.monthlyBudget(dec).available, 200000 + sign * entry.amount);
      },
    );

    test(
      '${entry.kind} installments count only in their own calendar month',
      () {
        final first = debt(entry.kind).record(Settlement(10001, dec, ''), dec);
        final finalPart = first.record(Settlement(first.pending, jan, ''), jan);
        final book = initial.setBudget(jan, 300000).put(finalPart, jan);
        expect(book.monthlyBudget(dec).available, 200000 + sign * 10001);
        expect(
          book.monthlyBudget(jan).available,
          300000 + sign * first.pending,
        );
        expect(book.monthlyBudget(DateTime(2026, 1)).available, 0);
      },
    );
  }

  for (final entry in [paid, received]) {
    testWidgets('Edit and reverse a ${entry.kind.name} history row', (
      tester,
    ) async {
      final t = Tracker(
        device: MemoryDevice((
          book: initial.put(entry, dec),
          prefs: const Preferences(),
        )),
        clock: () => dec,
      );
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(420, 1100);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ExpenseApp(tracker: t));
      await tester.pumpAndSettle();
      tester.element(find.byType(HomeScreen)).open(DetailsScreen(entry.id));
      await tester.pumpAndSettle();
      await tester.tap(find.text('31 Dec 2026'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '250');
      await tester.tap(find.text('SAVE CHANGES'));
      await tester.pumpAndSettle();
      expect(
        t.book.monthlyBudget(dec).available,
        entry.kind == Kind.pay ? 175000 : 225000,
      );
      expect(t.book.entries.single.history.single.amount, 25000);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      await tester.tap(find.text('31 Dec 2026'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reverse'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Reverse'),
        ),
      );
      await tester.pumpAndSettle();
      expect(t.book.entries.single.status, Status.pending);
      expect(t.book.monthlyBudget(dec).available, 200000);
    });
  }

  test(
    'Reversing an older collection preserves unique IDs on the next save',
    () {
      final partial = loan
          .record(Settlement(100, dec, ''), dec)
          .record(Settlement(100, dec, ''), dec);
      final updated = partial
          .revise(partial.history.first, null, dec)
          .record(Settlement(100, dec, ''), dec);
      expect(updated.history.map((s) => s.id).toSet(), hasLength(2));
      expect(updated.history.first, same(partial.history.last));
    },
  );

  testWidgets('Month rollover prompts once, validates and survives restart', (
    tester,
  ) async {
    var clock = jan.subtract(const Duration(seconds: 10));
    final device = MemoryDevice((
      book: initial.put(received, dec),
      prefs: const Preferences(),
    ));
    Tracker start() => Tracker(device: device, clock: () => clock);
    final t = start();
    await tester.pumpWidget(ExpenseApp(tracker: t));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('₹3,000'), findsOneWidget);
    clock = jan;
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(
      find.text('Starting monthly budget', findRichText: true),
      findsOneWidget,
    );
    final field = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, '0');
    await tester.tap(find.text('Save budget'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter a positive'), findsOneWidget);
    expect(t.book.budget(jan), 0);
    await tester.enterText(field, '3000');
    await tester.tap(find.text('Save budget'));
    await tester.pumpAndSettle();
    expect(t.book.budget(jan), 300000);
    expect(t.book.budget(dec), 200000);
    expect(t.book.monthlyBudget(dec).available, 300000);
    expect(t.book.monthlyBudget(jan).available, 300000);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(ExpenseApp(tracker: start()));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('₹3,000'), findsOneWidget);
  });

  testWidgets(
    'Resuming in a new month prompts and includes only new cash flows',
    (tester) async {
      var clock = dec;
      final data = initial.put(received, dec).put(bill, dec);
      final device = MemoryDevice((book: data, prefs: const Preferences()));
      final tracker = Tracker(device: device, clock: () => clock);
      await tester.pumpWidget(ExpenseApp(tracker: tracker));
      await tester.pumpAndSettle();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      clock = jan;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      final field = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(field, '3000.01');
      device.fail = true;
      await tester.tap(find.text('Save budget'));
      await tester.pumpAndSettle();
      expect(tracker.book.budget(jan), 0);
      expect(find.byType(AlertDialog), findsOneWidget);
      device.fail = false;
      await tester.tap(find.text('Save budget'));
      await tester.pumpAndSettle();
      expect(tracker.book.budget(jan), 300001);
      final payment = bill.record(Settlement(50000, jan, ''), jan);
      final context = tester.element(find.byType(HomeScreen));
      expect(
        await tracker.commit(context, data: tracker.book.put(payment, jan)),
        isTrue,
      );
      await tester.pumpAndSettle();
      expect(find.text('₹2,500.01'), findsOneWidget);
      tracker.selectMonth(dec);
      await tester.pumpAndSettle();
      expect(find.text('₹3,000'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
    },
  );

  testWidgets('A cold start after rollover uses the stored month keys', (
    tester,
  ) async {
    final data = initial.put(
      loan.record(Settlement(100000, jan, ''), jan),
      jan,
    );
    final device = MemoryDevice((book: data, prefs: const Preferences()));
    final tracker = Tracker(device: device, clock: () => jan);
    await tester.pumpWidget(ExpenseApp(tracker: tracker));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.enterText(find.byType(TextField), '3000');
    await tester.tap(find.text('Save budget'));
    await tester.pumpAndSettle();
    expect(find.text('₹4,000'), findsOneWidget);
    expect(tracker.book.monthlyBudget(dec).available, 200000);
    expect(tracker.book.budgets, {'2026-12': 200000, '2027-01': 300000});
  });

  testWidgets('Setup waits for unlock and Later leaves the month unset', (
    tester,
  ) async {
    final device = MemoryDevice((
      book: const Ledger(name: 'Test'),
      prefs: const Preferences(pin: 'test-verifier', biometric: true),
    ));
    final t = Tracker(device: device, clock: () => now);
    await tester.pumpWidget(ExpenseApp(tracker: t));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog, skipOffstage: false), findsNothing);
    expect(find.byType(HomeScreen), findsNothing);
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete digit'));
    await tester.pumpAndSettle();
    expect(t.locked, isTrue);
    await tester.tap(find.byTooltip('Unlock with biometrics'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    expect(t.book.budget(now), 0);
    expect(find.text('Set a budget'), findsOneWidget);
    final prefs = Preferences.fromJson(t.prefs.toJson());
    expect(prefs.deferredBudgetMonth, monthKey(now));
    await tester.pumpWidget(const SizedBox.shrink());
    final restarted = Tracker(device: t.device, clock: () => now);
    await tester.pumpWidget(ExpenseApp(tracker: restarted));
    await tester.pumpAndSettle();
    expect(restarted.locked, isTrue);
    await tester.tap(find.byTooltip('Unlock with biometrics'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Set a budget'), findsOneWidget);
  });
}
