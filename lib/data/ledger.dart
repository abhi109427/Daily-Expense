import 'dart:convert';
import 'package:characters/characters.dart';
import 'package:intl/intl.dart';

enum Kind {
  expense('Expense', 'Expenses'),
  pay('To Pay', 'To Pay'),
  receive('To Receive', 'To Receive');

  const Kind(this.label, this.tab);
  final String label, tab;
  bool get debt => this != expense;
  bool get outgoing => this == pay;
  String get done => outgoing ? 'Paid' : 'Received';
  String get event => outgoing ? 'Payment' : 'Collection';
}

enum Category {
  food,
  transportation,
  travel,
  bills,
  health,
  shopping,
  education,
  fun,
  other;

  String get label => name[0].toUpperCase() + name.substring(1);
}

enum Status {
  pending('Pending'),
  partPaid('Partially paid'),
  paid('Paid'),
  partReceived('Partially received'),
  received('Received');

  const Status(this.label);
  final String label;
  bool get complete => this == paid || this == received;
}

enum Order {
  newest('Newest first'),
  oldest('Oldest first'),
  high('Highest amount'),
  low('Lowest amount');

  const Order(this.label);
  final String label;
}

DateTime monthOf(DateTime d, [int offset = 0]) =>
    DateTime(d.year, d.month + offset);
DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);
String monthKey(DateTime d) => DateFormat('yyyy-MM').format(d);
String monthLabel(DateTime d) => DateFormat('MMMM yyyy').format(d);
String shortMonth(DateTime d) => DateFormat('MMM yyyy').format(d);
String dateLabel(DateTime d, DateTime now) {
  final today = dayOf(now);
  if (dayOf(d) == today) return 'Today';
  if (dayOf(d) == DateTime(today.year, today.month, today.day - 1)) {
    return 'Yesterday';
  }
  return DateFormat(d.year == now.year ? 'd MMM' : 'd MMM yy').format(d);
}

String dateTimeLabel(DateTime d) =>
    DateFormat('d MMM yyyy  •  h:mm a').format(d);
const maxPaise = 99999999999;
int? parseAmount(String s) {
  s = s.trim();
  if (!RegExp(r'^\d{1,9}(?:\.\d{1,2})?$').hasMatch(s)) return null;
  final parts = s.split('.');
  final n =
      int.parse(parts.first) * 100 +
      (parts.length == 1 ? 0 : int.parse(parts.last.padRight(2, '0')));
  return n > 0 ? n : null;
}

String decimal(int n) =>
    '${n ~/ 100}${n % 100 == 0 ? '' : '.${(n % 100).toString().padLeft(2, '0')}'}';
final _rupees = NumberFormat.decimalPattern('en_IN');
String money(int n) {
  final a = n.abs();
  return "${n < 0 ? '−' : ''}₹${_rupees.format(a ~/ 100)}${a % 100 == 0 ? '' : '.${(a % 100).toString().padLeft(2, '0')}'}";
}

String percent(double ratio) =>
    '${(ratio * 100).toStringAsFixed(ratio * 100 % 1 < 0.001 ? 0 : 1)}%';
void require(bool valid) {
  if (!valid) throw const FormatException('Invalid ledger data');
}

class Settlement {
  const Settlement(this.amount, this.date, this.note, {this.id});
  final String? id;
  final int amount;
  final DateTime date;
  final String note;
  Map<String, dynamic> toJson() => {
    'amount': amount,
    'date': date.toIso8601String(),
    'note': note,
    if (id != null) 'id': id,
  };
  factory Settlement.fromJson(Map<String, dynamic> j) => Settlement(
    j['amount'],
    DateTime.parse(j['date']),
    j['note'],
    id: j['id'],
  );
}

class Entry {
  const Entry({
    required this.id,
    required this.kind,
    required this.amount,
    required this.category,
    required this.created,
    this.person = '',
    this.description = '',
    this.history = const [],
  });
  final String id, person, description;
  final Kind kind;
  final int amount;
  final DateTime created;
  final Category category;
  final List<Settlement> history;
  String get title => kind.debt
      ? person
      : description.isEmpty
      ? category.label
      : description;
  int get settled => history.fold<int>(0, (n, s) => n + s.amount);
  int get pending => kind.debt ? amount - settled : 0;
  Status? get status {
    if (!kind.debt) return null;
    if (settled == 0) return Status.pending;
    if (pending == 0) return kind.outgoing ? Status.paid : Status.received;
    return kind.outgoing ? Status.partPaid : Status.partReceived;
  }

  Entry record(Settlement s, DateTime now) {
    if (kind == Kind.receive) {
      var sequence = history.length;
      final ids = history.map((item) => item.id).toSet();
      while (ids.contains('$id:$sequence')) {
        sequence++;
      }
      s = Settlement(s.amount, s.date, s.note, id: '$id:$sequence');
    }
    return _withHistory([...history, s], now);
  }

  Entry revise(Settlement original, Settlement? replacement, DateTime now) {
    final index = history.indexOf(original);
    require(index >= 0);
    final items = history.toList();
    if (replacement == null) {
      items.removeAt(index);
    } else {
      items[index] = Settlement(
        replacement.amount,
        replacement.date,
        replacement.note,
        id: original.id,
      );
    }
    return _withHistory(items, now);
  }

  Entry _withHistory(List<Settlement> items, DateTime now) {
    final updated = Entry(
      id: id,
      kind: kind,
      amount: amount,
      category: category,
      created: created,
      person: person,
      description: description,
      history: items,
    );
    updated.validate(now);
    return updated;
  }

  void validate(DateTime now) {
    require(
      id.isNotEmpty &&
          id.length <= 80 &&
          amount > 0 &&
          amount <= maxPaise &&
          created.year >= 1900 &&
          !dayOf(created).isAfter(dayOf(now)),
    );
    require(
      person.characters.length <= 60 &&
          description.characters.length <= 160 &&
          (kind.debt
              ? person.trim().isNotEmpty
              : person.isEmpty && history.isEmpty),
    );
    require(category != Category.other || description.trim().isNotEmpty);
    var balance = amount;
    for (final s in history) {
      require(
        s.amount > 0 &&
            s.amount <= balance &&
            s.note.characters.length <= 160 &&
            !dayOf(s.date).isBefore(dayOf(created)) &&
            !dayOf(s.date).isAfter(dayOf(now)),
      );
      balance -= s.amount;
    }
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'kind': kind.name,
    'amount': amount,
    'category': category.name,
    'created': created.toIso8601String(),
    'person': person,
    'description': description,
    'history': history,
  };
  factory Entry.fromJson(Map<String, dynamic> j) => Entry(
    id: j['id'],
    kind: Kind.values.byName(j['kind']),
    category: Category.values.byName(j['category']),
    amount: j['amount'],
    created: DateTime.parse(j['created']),
    person: j['person'],
    description: j['description'],
    history: [for (final v in j['history']) Settlement.fromJson(v)],
  );
}

extension Totals on Iterable<Entry> {
  int get total => fold<int>(0, (v, e) => v + e.amount);
  int get settled => fold<int>(0, (v, e) => v + e.settled);
  int get pending => fold<int>(0, (v, e) => v + e.pending);
  Iterable<Entry> ofKind(Kind k) => where((e) => e.kind == k);
  Iterable<Entry> during(DateTime m) =>
      where((e) => e.created.year == m.year && e.created.month == m.month);
}

class MonthlyBudget {
  const MonthlyBudget(this.initial, this.paid, this.received, this.expenses);

  final int initial, paid, received, expenses;
  int get available => initial + received - paid;
  double get used => initial + received == 0 ? 0 : paid / (initial + received);
}

class Ledger {
  const Ledger({
    this.name = '',
    this.budgets = const {},
    this.entries = const [],
  });
  final String name;
  final Map<String, int> budgets;
  final List<Entry> entries;
  int budget(DateTime m) => budgets[monthKey(m)] ?? 0;
  MonthlyBudget monthlyBudget(DateTime month, {int? initial}) {
    bool inMonth(DateTime date) =>
        date.year == month.year && date.month == month.month;
    var paid = 0, received = 0, expenses = 0;
    for (final entry in entries) {
      if (entry.kind == Kind.expense) {
        if (inMonth(entry.created)) expenses += entry.amount;
        continue;
      }
      // Each installment belongs to its own month, even on an older debt.
      for (final settlement in entry.history) {
        if (!inMonth(settlement.date)) continue;
        if (entry.kind == Kind.pay) {
          paid += settlement.amount;
        } else {
          received += settlement.amount;
        }
      }
    }
    return MonthlyBudget(initial ?? budget(month), paid, received, expenses);
  }

  Ledger rename(String value) =>
      Ledger(name: value, budgets: budgets, entries: entries);
  Ledger setBudget(DateTime m, int amount) => Ledger(
    name: name,
    budgets: {...budgets, monthKey(m): amount},
    entries: entries,
  );
  Ledger without(String id) => Ledger(
    name: name,
    budgets: budgets,
    entries: entries.where((e) => e.id != id).toList(),
  );
  Ledger put(Entry e, DateTime now) {
    e.validate(now);
    return Ledger(
      name: name,
      budgets: budgets,
      entries: [e, ...without(e.id).entries]
        ..sort((a, b) => b.created.compareTo(a.created)),
    );
  }

  String export() => jsonEncode({
    'format': 'daily-expense-tracker',
    'version': 1,
    'currency': 'INR',
    'name': name,
    'budgets': budgets,
    'entries': entries,
  });
  factory Ledger.restore(String source, DateTime now) {
    final j = jsonDecode(source);
    require(
      j['format'] == 'daily-expense-tracker' &&
          j['version'] == 1 &&
          j['currency'] == 'INR',
    );
    final String name = j['name'];
    require(name.trim().isNotEmpty && name.characters.length <= 40);
    final budgets = Map<String, int>.from(j['budgets']);
    for (final item in budgets.entries) {
      require(
        RegExp(r'^\d{4}-(0[1-9]|1[0-2])$').hasMatch(item.key) &&
            item.value > 0 &&
            item.value <= maxPaise,
      );
    }
    final ids = <String>{};
    final entries = <Entry>[];
    for (final raw in j['entries']) {
      final e = Entry.fromJson(raw);
      e.validate(now);
      require(ids.add(e.id));
      entries.add(e);
    }
    entries.sort((a, b) => b.created.compareTo(a.created));
    return Ledger(name: name, budgets: budgets, entries: entries);
  }

  String csv() {
    String cell(Object? v) {
      var s = v?.toString() ?? '';
      if (RegExp(r'^[\s]*[=+@\-\t\r\n]').hasMatch(s)) s = "'$s";
      return '"${s.replaceAll('"', '""')}"';
    }

    final out = StringBuffer('\uFEFF');
    void row(List<Object?> values) =>
        out.write('${values.map(cell).join(',')}\r\n');
    row([
      'ID',
      'Record',
      'Date',
      'Type',
      'Category',
      'Person',
      'Description or note',
      'Amount INR',
      'Settled INR',
      'Pending INR',
      'Status',
    ]);
    for (final e in entries) {
      row([
        e.id,
        'Transaction',
        e.created.toIso8601String(),
        e.kind.label,
        e.category.label,
        e.person,
        e.description,
        decimal(e.amount),
        if (e.kind.debt) decimal(e.settled) else '',
        if (e.kind.debt) decimal(e.pending) else '',
        e.status?.label,
      ]);
      for (final s in e.history) {
        row([
          e.id,
          e.kind.event,
          DateFormat('yyyy-MM-dd').format(s.date),
          e.kind.label,
          e.category.label,
          e.person,
          s.note,
          decimal(s.amount),
          '',
          '',
          '',
        ]);
      }
    }
    return out.toString();
  }
}

class Query {
  const Query({
    this.kind,
    this.category,
    this.status,
    this.start,
    this.end,
    this.order = Order.newest,
  });
  final Kind? kind;
  final Category? category;
  final Status? status;
  final DateTime? start, end;
  final Order order;
  bool get advanced =>
      category != null ||
      status != null ||
      start != null ||
      order != Order.newest;
  Query tab(Kind? k) => Query(
    kind: k,
    category: category,
    start: start,
    end: end,
    order: order,
    status: statusesFor(k).contains(status) ? status : null,
  );
  static List<Status> statusesFor(Kind? kind) => switch (kind) {
    Kind.expense => [],
    Kind.pay => [Status.pending, Status.partPaid, Status.paid],
    Kind.receive => [Status.pending, Status.partReceived, Status.received],
    null => Status.values,
  };
  List<Entry> apply(List<Entry> entries, [String text = '']) {
    final term = text.toLowerCase().trim();
    final result = entries
        .where(
          (e) =>
              (kind == null || kind == e.kind) &&
              (category == null || category == e.category) &&
              (status == null || status == e.status) &&
              (start == null || !dayOf(e.created).isBefore(start!)) &&
              (end == null || !dayOf(e.created).isAfter(end!)) &&
              [
                e.person,
                e.description,
                e.category.label,
                e.kind.label,
                decimal(e.amount),
                money(e.amount),
              ].any((s) => s.toLowerCase().contains(term)),
        )
        .toList();
    return result..sort(
      (a, b) => switch (order) {
        Order.newest => b.created.compareTo(a.created),
        Order.oldest => a.created.compareTo(b.created),
        Order.high => b.amount.compareTo(a.amount),
        Order.low => a.amount.compareTo(b.amount),
      },
    );
  }
}
