import 'package:daily_expense_tracker/app.dart';
import 'package:daily_expense_tracker/data/device.dart';
import 'package:daily_expense_tracker/data/ledger.dart';
import 'package:material_ui/material_ui.dart';

import '../tool/sample.dart';
export '../tool/sample.dart';

class MemoryDevice implements Device {
  MemoryDevice(this.state);
  Snapshot state;
  bool fail = false;
  @override
  Future<Snapshot> load(DateTime time) async => state;
  @override
  Future<void> save(Snapshot value) async {
    if (fail) throw StateError('Disk full');
    state = value;
  }

  @override
  Future<bool> export(String name, String source) async => true;
  @override
  Future<String?> pickBackup() async => state.book.export();
  @override
  Future<bool> identify() async => true;
}

Tracker demo({ThemeMode mode = ThemeMode.light, Ledger? data}) {
  final state = (book: data ?? sample(), prefs: Preferences(theme: mode));
  return Tracker(device: MemoryDevice(state), clock: () => now)
    ..loading = false
    ..book = state.book
    ..prefs = state.prefs;
}
