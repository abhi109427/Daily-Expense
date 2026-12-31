import 'package:daily_expense_tracker/data/ledger.dart';
import 'package:flutter_test/flutter_test.dart';
import 'fixture.dart';

void main() {
  final date = DateTime(2026, 12, 10);
  Entry debt({
    String name = 'Sam',
    Kind kind = Kind.pay,
    Category category = Category.food,
    String reason = '',
  }) => Entry(
    id: 'lunch',
    kind: kind,
    category: category,
    amount: 1050,
    created: date,
    person: name,
    description: reason,
  );

  test('Amounts retain exact paise and reject invalid input', () {
    expect(parseAmount('0.01'), 1);
    expect(parseAmount(' 19.9 '), 1990);
    expect(parseAmount(decimal(12003)), 12003);
    for (final input in ['0', '0.00', '-1', '5.321', '1e3', 'text', '']) {
      expect(parseAmount(input), isNull);
    }
  });

  test('Profile names at the visible character limit survive reload', () {
    final book = Ledger(name: 'કિ' * 40);
    expect(Ledger.restore(book.export(), now).name, book.name);
    expect(
      () => Ledger.restore(book.rename('કિ' * 41).export(), now),
      throwsFormatException,
    );
  });

  test('People, descriptions and notes use the form character limits', () {
    final entry = debt(name: 'કિ' * 60, reason: '🧾' * 160);
    final updated = entry.record(Settlement(100, now, '🧾' * 160), now);
    final data = const Ledger(name: 'Sam').put(updated, now);
    expect(Ledger.restore(data.export(), now).export(), data.export());
    expect(() => debt(name: 'કિ' * 61).validate(now), throwsFormatException);
    expect(() => debt(reason: '🧾' * 161).validate(now), throwsFormatException);
    expect(
      () => entry.record(Settlement(100, now, '🧾' * 161), now),
      throwsFormatException,
    );
  });

  test('Debts need a person and Other needs a reason', () {
    for (final kind in [Kind.pay, Kind.receive]) {
      expect(
        () => debt(name: ' ', kind: kind).validate(now),
        throwsFormatException,
      );
    }
    expect(
      () => debt(category: Category.other).validate(now),
      throwsFormatException,
    );
    debt(category: Category.other, reason: 'Lunch').validate(now);
  });

  for (final kind in [Kind.pay, Kind.receive]) {
    test('Partial and full settlements retain history for ${kind.name}', () {
      final initial = debt(kind: kind);
      final partial = initial.record(Settlement(500, date, 'First'), now);
      expect(initial.pending, 1050);
      expect(partial.pending, 550);
      expect(
        () => partial.record(Settlement(551, now, ''), now),
        throwsFormatException,
      );
      final full = partial.record(Settlement(550, now, 'Last'), now);
      expect(full.pending, 0);
      expect(full.history.map((item) => item.note), ['First', 'Last']);
      expect(
        () => full.record(Settlement(1, now, ''), now),
        throwsFormatException,
      );
    });
  }

  test('Reject settlements on an expense or outside the date range', () {
    expect(
      () => debt(
        name: '',
        kind: Kind.expense,
      ).record(Settlement(1, now, ''), now),
      throwsFormatException,
    );
    for (final invalid in [DateTime(2026, 12, 9), DateTime(2026, 12, 24)]) {
      expect(
        () => debt().record(Settlement(1, invalid, ''), now),
        throwsFormatException,
      );
    }
  });

  test('Filters include the end day and combine with search', () {
    final data = [debt(), ...sample().entries];
    final query = Query(kind: Kind.pay, start: date, end: date);
    expect(query.apply(data, 'sAm').single.id, 'lunch');
    expect(query.apply(data, 'missing'), isEmpty);
  });

  test('Backups preserve entries, monthly limits and settlement history', () {
    final data = sample().put(
      debt().record(Settlement(10, now, 'Cash'), now),
      now,
    );
    final restored = Ledger.restore(data.export(), now);
    expect(restored.export(), data.export());
    expect(restored.budget(now), 2000000);
    expect(restored.entries.singleWhere((e) => e.id == 'lunch').pending, 1040);
    expect(restored.without('lunch').entries.length, data.entries.length - 1);
    expect(() => Ledger.restore('{}', now), throwsFormatException);
  });
}
