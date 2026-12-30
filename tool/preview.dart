import 'package:daily_expense_tracker/app.dart';
import 'package:daily_expense_tracker/data/device.dart';
import 'package:daily_expense_tracker/data/ledger.dart';
import 'package:material_ui/material_ui.dart';

import 'sample.dart';

/// A disposable, independent ledger per browser frame.
class PreviewDevice extends Device {
  PreviewDevice(this.state);
  Snapshot state;

  @override
  Future<Snapshot> load(DateTime time) async => state;

  @override
  Future<void> save(Snapshot value) async {
    state = value;
  }

  @override
  Future<bool> identify() async => false;
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final blank = Uri.base.queryParameters['start'] == 'empty';
  final state = (
    book: blank ? const Ledger() : sample(),
    prefs: const Preferences(theme: ThemeMode.light),
  );
  final tracker = Tracker(device: PreviewDevice(state), clock: () => now);
  runApp(ExpenseApp(tracker: tracker));
}
