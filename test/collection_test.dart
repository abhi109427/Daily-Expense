import 'dart:io';

import 'package:daily_expense_tracker/app.dart';
import 'package:daily_expense_tracker/data/device.dart';
import 'package:daily_expense_tracker/data/ledger.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'fixture.dart';

final original = Entry(
  id: 'rahul',
  kind: Kind.receive,
  amount: 100000,
  category: Category.food,
  person: 'Rahul',
  created: now.subtract(const Duration(days: 2)),
);
final ledger = const Ledger(
  name: 'Test',
).setBudget(now, 200000).put(original, now);
final first = original.record(Settlement(30000, original.created, 'Cash'), now);

Future<void> openPage(WidgetTester tester, Tracker t, Widget page) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(420, 1100);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ExpenseApp(tracker: t));
  await tester.pumpAndSettle();
  tester.element(find.byType(HomeScreen)).open(page);
  await tester.pumpAndSettle();
}

Future<void> collect(WidgetTester tester, String amount) async {
  await tester.enterText(find.byType(TextField).first, amount);
  await tester.tap(find.text('RECORD COLLECTION'));
  await tester.pumpAndSettle();
}

void expectPair(String label, int amount) {
  expect(
    find.byWidgetPredicate(
      (w) => w is Pair && w.label == label && w.value == money(amount),
    ),
    findsOneWidget,
  );
}

final budgetLedger = const Ledger(name: 'Test')
    .setBudget(now, 2000000)
    .put(
      Entry(
        id: 'food',
        kind: Kind.expense,
        category: Category.food,
        amount: 500000,
        created: now,
      ),
      now,
    );

void main() {
  testWidgets('Only actual collections increase both budget balances', (
    tester,
  ) async {
    final t = demo(data: budgetLedger);
    await openPage(tester, t, BudgetScreen(month: now));
    BuildContext budgetContext() => tester.element(find.byType(BudgetScreen));

    void checkBudget(int available) {
      expectPair('Expenses', 500000);
      expectPair('Available budget', available);
      expect(t.book.budget(now), 2000000);
      final home = find.byType(BudgetCard, skipOffstage: false);
      expect(tester.widget<BudgetCard>(home).summary.expenses, 500000);
      expect(
        find.descendant(
          of: home,
          matching: find.text(money(available), skipOffstage: false),
          skipOffstage: false,
        ),
        findsOneWidget,
      );
    }

    Future<void> add(Entry entry) async {
      final book = t.book.put(entry, now);
      expect(await t.commit(budgetContext(), data: book), isTrue);
      await tester.pumpAndSettle();
    }

    checkBudget(2000000);
    final receivable = Entry(
      id: 'loan',
      kind: Kind.receive,
      amount: 300000,
      person: 'Rahul',
      category: Category.food,
      created: now,
    );
    await add(receivable);
    checkBudget(2000000);
    final bill = Entry(
      id: 'bill',
      kind: Kind.pay,
      amount: 200000,
      person: 'Sam',
      category: Category.bills,
      created: now,
    );
    await add(bill);
    checkBudget(2000000);

    for (final (i, amount) in ['1000', '500', '1500'].indexed) {
      final current = t.book.entries.ofKind(Kind.receive).single;
      budgetContext().open(SettlementScreen(current));
      await tester.pumpAndSettle();
      await collect(tester, amount);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      final e = t.book.entries.ofKind(Kind.receive).single;
      expect(e.id, receivable.id);
      expect(e.amount, 300000);
      expect(e.settled, [100000, 150000, 300000][i]);
      expect(e.pending, [200000, 150000, 0][i]);
      expect(e.status, i == 2 ? Status.received : Status.partReceived);
      expect(e.history, hasLength(i + 1));
      expect(t.book.entries, hasLength(3));
      expect(t.book.entries.ofKind(Kind.pay).single, same(bill));
      checkBudget(2000000 + e.settled);
    }
  });

  testWidgets('Expense edits and deletion leave collections intact', (
    tester,
  ) async {
    final t = demo(data: budgetLedger.put(first, now));
    await openPage(tester, t, BudgetScreen(month: now));
    for (final amount in [200000, 150000, 0]) {
      final book = amount == 0
          ? t.book.without('extra')
          : t.book.put(
              Entry(
                id: 'extra',
                kind: Kind.expense,
                category: Category.travel,
                amount: amount,
                created: now,
              ),
              now,
            );
      final context = tester.element(find.byType(BudgetScreen));
      expect(await t.commit(context, data: book), isTrue);
      await tester.pumpAndSettle();
      expectPair('Expenses', 500000 + amount);
      expectPair('Available budget', 2030000);
      expect(t.book.entries.ofKind(Kind.receive).single, same(first));
    }
  });

  test('Equal collections retain distinct IDs alongside legacy history', () {
    final legacy = Entry.fromJson({
      ...original.toJson(),
      'history': [Settlement(1, original.created, 'Legacy').toJson()],
    });
    final updated = legacy
        .record(Settlement(123, now, ''), now)
        .record(Settlement(123, now, ''), now);
    final saved = Ledger.restore(
      ledger.put(updated, now).export(),
      now,
    ).entries.single;
    expect(saved.settled, 247);
    expect(saved.pending, 99753);
    expect(saved.history.first.toJson(), legacy.history.single.toJson());
    expect(
      saved.history.skip(1).map((s) => s.id).whereType<String>().toSet(),
      hasLength(2),
    );
  });

  testWidgets('To Pay still supports partial and full payments', (
    tester,
  ) async {
    final bill = Entry(
      id: 'bill',
      kind: Kind.pay,
      person: 'Sam',
      amount: 50000,
      created: now,
      category: Category.bills,
    );
    final t = demo(data: ledger.put(bill, now));
    await openPage(tester, t, DetailsScreen(bill.id));
    for (final (amount, status) in [
      ('200', Status.partPaid),
      ('300', Status.paid),
    ]) {
      await tester.tap(find.text('Record payment'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, amount);
      await tester.tap(find.text('RECORD PAYMENT'));
      await tester.pumpAndSettle();
      expect(t.book.entries.ofKind(Kind.pay).single.status, status);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    }
    expect(t.book.entries.ofKind(Kind.pay).pending, 0);
    expect(t.book.entries.ofKind(Kind.receive).pending, 100000);
  });

  testWidgets('New receivables start pending with no collections', (
    tester,
  ) async {
    final t = demo(data: const Ledger(name: 'Test').setBudget(now, 200000));
    await openPage(tester, t, const EditorScreen());
    await tester.tap(find.text('To Receive'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '1000');
    await tester.enterText(find.byType(TextField).at(1), 'Rahul');
    await tester.tap(find.text('Food'));
    await tester.tap(find.text('SAVE TRANSACTION'));
    await tester.pumpAndSettle();
    final entry = t.book.entries.single;
    expect(entry.kind, Kind.receive);
    expect(entry.person, 'Rahul');
    expect(entry.pending, 100000);
    expect(entry.settled, 0);
    expect(entry.status, Status.pending);
  });

  testWidgets('An older collection form appends to the latest saved history', (
    tester,
  ) async {
    final t = demo(data: ledger.put(first, now));
    await openPage(tester, t, SettlementScreen(original));
    await collect(tester, '200');
    final entry = t.book.entries.single;
    expect(entry.settled, 50000);
    expect(entry.history.first.note, 'Cash');
    expect(entry.history.first.date, original.created);
    expect(entry.history.last.date, now);
  });

  testWidgets('An older edit cannot erase a newer collection', (tester) async {
    final t = demo(data: ledger.put(first, now));
    await openPage(tester, t, EditorScreen(original: original));
    await tester.tap(find.text('SAVE CHANGES'));
    await tester.pumpAndSettle();
    expect(t.book.entries.single.settled, 30000);
  });
  testWidgets('Collections refresh details, transactions, home and reports', (
    tester,
  ) async {
    final t = demo(data: ledger);
    await openPage(tester, t, DetailsScreen(original.id));
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('0% received'), findsOneWidget);
    for (final (amount, total, status) in [
      ('300', 30000, Status.partReceived),
      ('200', 50000, Status.partReceived),
      ('500', 100000, Status.received),
    ]) {
      await tester.tap(find.text('Record collection'));
      await tester.pumpAndSettle();
      await collect(tester, amount);
      final e = t.book.entries.single;
      expect(e.amount, 100000);
      expect(e.settled, total);
      expect(e.pending, 100000 - total);
      expect(e.status, status);
      expect(find.text(status.label), findsOneWidget);
      expect(find.text('${total ~/ 1000}% received'), findsOneWidget);
      expectPair('Original amount', 100000);
      expectPair('Total received', total);
      expectPair('Remaining', e.pending);
      await tester.pageBack();
      t.navigate(0);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(
        tester
            .widgetList<SummaryCard>(find.byType(SummaryCard))
            .singleWhere((c) => c.kind == Kind.receive)
            .amount,
        e.pending,
      );
      t.navigate(3);
      await tester.pumpAndSettle();
      if (amount == '300') {
        await tester.tap(find.text('To Receive'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Collections'));
        await tester.pumpAndSettle();
      }
      expect(
        tester.widget<TrendChart>(find.byType(TrendChart)).values.last,
        total,
      );
      expectPair('Received', total);
      expectPair('Pending', e.pending);
      expectPair('Rahul', e.pending);
      t.navigate(1);
      await tester.pumpAndSettle();
      expect(find.text(status.label), findsOneWidget);
      await tester.tap(find.text('Rahul'));
      await tester.pumpAndSettle();
      expect(find.text('${total ~/ 1000}% received'), findsOneWidget);
    }
    expect(find.text('Record collection'), findsNothing);
    expect(t.book.entries.single.history.map((s) => s.amount), [
      30000,
      20000,
      50000,
    ]);
  });
  testWidgets('Invalid, excessive and closed collections do not save', (
    tester,
  ) async {
    final t = demo(data: ledger);
    await openPage(tester, t, SettlementScreen(original));
    for (final input in ['0', '-1', '1200']) {
      await collect(tester, input);
      expect(t.book, same(ledger));
      expect(find.textContaining('Enter '), findsOneWidget);
    }
    final context = tester.element(find.byType(SettlementScreen));
    for (final book in [
      ledger.put(first, now),
      ledger.put(first.record(Settlement(70000, now, ''), now), now),
      ledger.without(original.id),
      ledger.put(
        Entry(
          id: original.id,
          kind: Kind.pay,
          amount: original.amount,
          category: original.category,
          created: now,
          person: original.person,
        ),
        now,
      ),
    ]) {
      await t.commit(context, data: book);
      await tester.pumpAndSettle();
      await collect(tester, '701');
      expect(t.book, same(book));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('Save failure allows retry and rapid taps save once', (
    tester,
  ) async {
    final t = demo(data: ledger);
    final device = t.device as MemoryDevice;
    await openPage(tester, t, SettlementScreen(original));
    device.fail = true;
    await collect(tester, '300');
    expect(t.book, same(ledger));
    expect(find.textContaining('Couldn’t save changes'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    device.fail = false;
    final submit = tester
        .widget<FilledButton>(find.byType(FilledButton))
        .onPressed!;
    submit();
    submit();
    await tester.pumpAndSettle();
    expect(device.state.book.entries.single.history.single.amount, 30000);
    expect(t.book.entries.single.pending, 70000);
  });

  test(
    'Encrypted ledger retains each collection across tracker restarts',
    () async {
      final dir = await Directory.systemTemp.createTemp('collection-test-');
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'getApplicationSupportDirectory');
        return dir.path;
      });
      addTearDown(() async {
        messenger.setMockMethodCallHandler(channel, null);
        await dir.delete(recursive: true);
      });
      FlutterSecureStorage.setMockInitialValues({});
      var book = budgetLedger.put(original, now);
      final dates = [
        original.created,
        now.subtract(const Duration(days: 1)),
        now,
      ];
      for (final (i, amount) in [30000, 20000, 50000].indexed) {
        final next = book.entries
            .ofKind(Kind.receive)
            .single
            .record(Settlement(amount, dates[i], 'Part $i'), now);
        await Device().save((
          book: book.put(next, now),
          prefs: const Preferences(),
        ));
        final restarted = Tracker(clock: () => now);
        await restarted.start();
        expect(restarted.failed, isFalse);
        book = restarted.book;
        expect(book.budget(now), 2000000);
        expect(book.entries.during(now).ofKind(Kind.expense).total, 500000);
        final e = book.entries.ofKind(Kind.receive).single;
        expect(e.settled, [30000, 50000, 100000][i]);
        expect(book.monthlyBudget(now).available, 2000000 + e.settled);
        expect(e.pending, original.amount - e.settled);
        expect(e.status, i == 2 ? Status.received : Status.partReceived);
        expect(e.history.map((s) => s.date), dates.take(i + 1));
        expect(
          e.history.map((s) => s.id).whereType<String>().toSet(),
          hasLength(i + 1),
        );
        expect(
          e.history.map((s) => s.note),
          ['Part 0', 'Part 1', 'Part 2'].take(i + 1),
        );
      }
    },
  );
  testWidgets('Collection trend uses cash dates across months', (tester) async {
    final earlier =
        Entry(
              id: 'old',
              kind: Kind.receive,
              amount: 100000,
              person: 'Rahul',
              category: Category.food,
              created: monthOf(now, -1),
            )
            .record(Settlement(30000, monthOf(now, -1), ''), now)
            .record(Settlement(20000, now, ''), now);
    final t = demo(data: ledger.put(earlier, now))..navigate(3);
    await tester.pumpWidget(ExpenseApp(tracker: t));
    await tester.pumpAndSettle();
    await tester.tap(find.text('To Receive'));
    await tester.pumpAndSettle();
    List<int> trend() =>
        tester.widget<TrendChart>(find.byType(TrendChart)).values;
    expect(trend().skip(10), [100000, 100000]);
    await tester.ensureVisible(find.text('Collections'));
    await tester.tap(find.text('Collections'));
    await tester.pumpAndSettle();
    expect(trend().skip(10), [30000, 20000]);
  });

  testWidgets('Creating and editing an expense preserves collections', (
    tester,
  ) async {
    final t = demo(data: ledger.put(first, now));
    await openPage(tester, t, const EditorScreen());
    await tester.enterText(find.byType(TextField).first, '12.34');
    await tester.tap(find.text('Food'));
    await tester.tap(find.text('SAVE TRANSACTION'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    final expense = t.book.entries.ofKind(Kind.expense).single;
    expect(expense.amount, 1234);
    tester
        .element(find.byType(HomeScreen))
        .open(EditorScreen(original: expense));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '23.45');
    await tester.tap(find.text('SAVE CHANGES'));
    await tester.pumpAndSettle();
    expect(t.book.entries.ofKind(Kind.expense).total, 2345);
    expect(t.book.entries.ofKind(Kind.receive).settled, 30000);
  });
}
