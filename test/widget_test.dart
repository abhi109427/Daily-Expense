import 'package:daily_expense_tracker/app.dart';
import 'package:daily_expense_tracker/data/ledger.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'fixture.dart';
import 'fonts.dart';

void main() {
  testWidgets('Dashboard isolates spending and links to monthly payables', (
    tester,
  ) async {
    final t = demo();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ExpenseApp(tracker: t));
    await tester.pumpAndSettle();
    expect(find.text('₹20,000'), findsOneWidget);
    expect(find.text('₹8,500'), findsOneWidget);
    await tester.tap(find.text('₹2,400'));
    await tester.pumpAndSettle();
    expect(t.query.kind, Kind.pay);
    expect(t.query.start, DateTime(2026, 12));
    expect(find.text('Rohan Mehta'), findsOneWidget);
    expect(find.text('Cab to work'), findsNothing);
  });

  testWidgets('Home counts each To Pay once through partial and full payment', (
    tester,
  ) async {
    final expense = Entry(
      id: 'expense',
      kind: Kind.expense,
      category: Category.food,
      amount: 850000,
      created: now,
    );
    var bill = Entry(
      id: 'bill',
      kind: Kind.pay,
      category: Category.bills,
      amount: 240000,
      person: 'Sam',
      created: now,
    );
    final t = demo(
      data: const Ledger(
        name: 'Aarav Shah',
      ).setBudget(now, 2000000).put(expense, now),
    );
    await tester.pumpWidget(ExpenseApp(tracker: t));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(HomeScreen));
    expect(find.text('₹20,000'), findsOneWidget);

    for (final (payment, left, used) in [
      (0, '₹20,000', '0% used'),
      (100000, '₹19,000', '5% used'),
      (140000, '₹17,600', '12% used'),
    ]) {
      if (payment > 0) {
        bill = bill.record(Settlement(payment, now, ''), now);
      }
      await t.commit(context, data: t.book.put(bill, now));
      await tester.pumpAndSettle();
      expect(find.text(left), findsOneWidget);
      expect(find.text(used), findsOneWidget);
    }
    await t.commit(context, data: t.book.setBudget(now, 150000));
    await tester.pumpAndSettle();
    expect(find.text('Available budget'), findsOneWidget);
    expect(find.text('−₹900'), findsOneWidget);
  });

  testWidgets('Home View all resets a previous search on the All tab', (
    tester,
  ) async {
    final t = demo()..navigate(1);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ExpenseApp(tracker: t));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'no match');
    await tester.pumpAndSettle();
    expect(find.text('Rohan Mehta'), findsNothing);
    t.navigate(0);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('View all'));
    await tester.tap(find.text('View all'));
    await tester.pumpAndSettle();
    expect(t.index, 1);
    expect(find.text('Rohan Mehta'), findsOneWidget);
  });

  for (final scale in [1.0, 1.5]) {
    testWidgets(
      'Small phone supports navigation and keyboard at scale $scale',
      (tester) async {
        await tester.runAsync(loadFonts);
        final t = demo();
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(320, 640);
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(ExpenseApp(tracker: t));
        await tester.pumpAndSettle();
        for (final index in [1, 3, 4, 0]) {
          t.navigate(index);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
        Navigator.of(
          tester.element(find.byType(HomeScreen)),
        ).push(MaterialPageRoute<void>(builder: (_) => const EditorScreen()));
        await tester.pumpAndSettle();
        tester.view.viewInsets = const FakeViewPadding(bottom: 280);
        await tester.pumpAndSettle();
        expect(find.byType(EditorScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
