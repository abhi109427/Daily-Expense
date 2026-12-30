import 'package:daily_expense_tracker/data/ledger.dart';

final now = DateTime(2026, 12, 23, 10, 15);

Ledger sample() {
  Ledger book = const Ledger(name: 'Aarav Shah').setBudget(now, 2000000);
  void add(
    int days,
    int amount,
    Category cat,
    String title, {
    Kind kind = Kind.expense,
    String person = '',
    int paid = 0,
    int hours = 0,
  }) {
    final date = now.subtract(Duration(days: days, hours: hours));
    book = book.put(
      Entry(
        id: 'demo-${book.entries.length}',
        created: date,
        category: cat,
        description: title,
        amount: amount * 100,
        kind: kind,
        person: person,
        history: [
          if (paid > 0)
            Settlement(
              paid * 100,
              date.add(Duration(days: days ~/ 2)),
              'Bank transfer',
            ),
        ],
      ),
      now,
    );
  }

  add(0, 280, Category.food, 'Breakfast at Blue Tokai');
  add(
    0,
    2000,
    Category.travel,
    'Weekend stay',
    kind: Kind.pay,
    person: 'Rohan Mehta',
    hours: 1,
  );
  add(1, 160, Category.transportation, 'Cab to work');
  add(
    1,
    3000,
    Category.bills,
    'Shared utilities',
    kind: Kind.receive,
    person: 'Priya Patel',
    paid: 1200,
    hours: 1,
  );
  add(2, 1450, Category.shopping, 'New sneakers');
  add(3, 1210, Category.food, 'Team lunch');
  add(
    4,
    1500,
    Category.fun,
    'Concert tickets',
    kind: Kind.pay,
    person: 'Dev Rao',
    paid: 1100,
  );
  add(6, 2950, Category.bills, 'Electricity bill');
  add(8, 650, Category.fun, 'Movie tickets');
  add(10, 1100, Category.food, 'Groceries');
  add(
    11,
    3000,
    Category.travel,
    'Train tickets',
    kind: Kind.receive,
    person: 'Neha Sharma',
  );
  add(12, 300, Category.health, 'Pharmacy');
  add(14, 400, Category.transportation, 'Metro card');
  add(
    18,
    550,
    Category.food,
    'Dinner',
    kind: Kind.pay,
    person: 'Isha Desai',
    paid: 550,
  );
  for (int i = 1; i <= 11; i++) {
    final d = now
        .difference(DateTime(now.year, now.month - i, 11, 10, 15))
        .inDays;
    add(
      d,
      [
        0,
        6750,
        10200,
        8100,
        5350,
        7450,
        11400,
        8800,
        6300,
        7100,
        4900,
        6900,
      ][i],
      Category.bills,
      'Rent and utilities',
    );
    add(
      d + 1,
      400 + (i * 711) % 2400,
      Category.food,
      'Shared dinner',
      person: 'Dev Rao',
      kind: Kind.pay,
      paid: 350,
    );
    add(
      d + 2,
      850 + (i * 923) % 3100,
      Category.travel,
      'Travel booking',
      person: 'Priya Patel',
      kind: Kind.receive,
      paid: 800,
    );
  }
  return book;
}
