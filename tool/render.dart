import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:daily_expense_tracker/app.dart';
import 'package:daily_expense_tracker/data/ledger.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import '../test/fixture.dart';
import '../test/fonts.dart';

Future<void> png(ui.Image image, String path) async {
  final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
  await File(path).writeAsBytes(bytes.buffer.asUint8List());
  image.dispose();
}

Future<void> icons() async {
  Future<void> draw(int n, String path, {bool launch = false}) async {
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec);
    if (launch) {
      canvas.clipRRect(
        RRect.fromLTRBR(
          0,
          0,
          n.toDouble(),
          n.toDouble(),
          Radius.circular(n * .29),
        ),
      );
    }
    canvas.drawColor(const Color(0xff075452), BlendMode.src);
    const BrandMark().paint(canvas, Size.square(n.toDouble()));
    await png(await rec.endRecording().toImage(n, n), path);
  }

  const folder = 'ios/Runner/Assets.xcassets';
  for (final f in Directory('$folder/AppIcon.appiconset').listSync()) {
    final m = RegExp(
      r'Icon-App-([.0-9]+)x[.0-9]+@(\d)x.png',
    ).firstMatch(f.path);
    if (m != null) {
      await draw((double.parse(m[1]!) * int.parse(m[2]!)).round(), f.path);
    }
  }
  for (int i = 1; i <= 3; i++) {
    await draw(
      76 * i,
      '$folder/LaunchImage.imageset/LaunchImage${i == 1 ? '' : '@${i}x'}.png',
      launch: true,
    );
  }
  for (final density in {
    'mdpi': 48,
    'hdpi': 72,
    'xhdpi': 96,
    'xxhdpi': 144,
    'xxxhdpi': 192,
  }.entries) {
    final path = 'android/app/src/main/res/mipmap-${density.key}';
    await draw(density.value, '$path/ic_launcher.png');
    await draw(
      (density.value * 76 / 48).round(),
      '$path/launch_image.png',
      launch: true,
    );
  }
  await draw(192, 'docs/screens/brand.png', launch: true);
}

void main() {
  testWidgets('Render the product gallery', (tester) async {
    await tester.runAsync(() async {
      await loadFonts();
      await icons();
    });
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    final regions = <String, List<Object>>{};
    for (final dark in [false, true]) {
      final theme = dark ? ThemeMode.dark : ThemeMode.light;
      late Tracker t;
      Future<void> root({
        Widget? view,
        int index = 0,
        Ledger? data,
        double height = 844,
      }) async {
        tester.view.physicalSize = Size(390, height);
        t = demo(mode: theme, data: data)..index = index;
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: ExpenseApp(key: UniqueKey(), tracker: t, preview: view),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
      }

      Future<void> capture(String name) async {
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 450));
        expect(tester.takeException(), isNull, reason: name);
        // Keep the component reference in sync with the real layouts.
        void region(String id, Finder finder) {
          final rect = tester.getRect(finder.first);
          final bounds = <Object>[
            name,
            rect.left,
            rect.top,
            rect.width,
            rect.height,
          ];
          expect(
            (Offset.zero & tester.view.physicalSize).contains(rect.center),
            isTrue,
            reason: id,
          );
          if (dark) {
            expect(bounds, regions[id], reason: id);
          } else {
            regions[id] = bounds;
          }
        }

        switch (name) {
          case 'home':
            region('budget', find.byType(BudgetCard));
            region('summary', find.byType(SummaryCard));
            final scaffold = tester.widget<Scaffold>(
              find.byType(Scaffold).first,
            );
            region('nav', find.byWidget(scaffold.bottomNavigationBar!));
          case 'transactions':
            region('transaction', find.byType(TransactionTile));
            region('status', find.byType(StatusBadge));
            region('search', find.byType(SearchInput));
            region('tabs', find.byType(KindTabs));
          case 'filter':
            region('secondary', find.byType(Secondary));
            region(
              'chips',
              find.ancestor(
                of: find.byType(ChoiceChip).first,
                matching: find.byType(Wrap),
              ),
            );
          case 'add':
            region('amount', find.byType(AmountField));
            region('categories', find.byType(CategoryGrid));
            region('primary', find.byType(Primary));
          case 'pay':
            region('field', find.byType(Field));
          case 'reports':
            region('chart', find.byType(ChartPanel));
          case 'empty':
            region('empty', find.byType(Empty));
          case 'details':
            region('settlement', find.byType(SettlementSummary));
          case 'delete':
            region(
              'dialog',
              find.descendant(
                of: find.byType(AlertDialog),
                matching: find.byType(Material),
              ),
            );
        }

        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          await png(
            await boundary.toImage(pixelRatio: 2),
            'docs/screens/${dark ? 'dark' : 'light'}-$name.png',
          );
        });
      }

      Future<void> tap(String text) async {
        final f = find.text(text).first;
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      Future<void> push(Widget page, {double height = 844}) async {
        await root(height: height);
        tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .push(MaterialPageRoute(builder: (_) => page));
        await tester.pumpAndSettle();
      }

      await root();
      await capture('home');
      await root(index: 1);
      await capture('transactions');
      await tester.tap(find.byTooltip('Filter and sort'));
      await tester.pumpAndSettle();
      await capture('filter');
      await root(index: 1);
      await tester.enterText(find.byType(TextField), 'Priya');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await capture('search');
      await root(index: 1, data: const Ledger(name: 'Aarav Shah'));
      await capture('empty');
      await push(const EditorScreen());
      await tester.enterText(find.byType(TextField).first, '480');
      await tap('Food');
      await capture('add');
      await tap('To Pay');
      await capture('pay');
      await tap('To Receive');
      await capture('receive');
      await tap('Other');
      await tap('SAVE TRANSACTION');
      await capture('validation');
      final entry = t.book.entries.firstWhere((e) => e.kind == Kind.receive);
      final debt = t.book.entries.firstWhere((e) => e.kind == Kind.pay);
      await push(DetailsScreen(entry.id), height: 936);
      await capture('details');
      await tap('Delete transaction');
      await capture('delete');
      await push(DetailsScreen(debt.id));
      await capture('payable');
      await push(DetailsScreen(t.book.entries.first.id));
      await capture('expense');
      await push(EditorScreen(original: entry));
      await capture('edit');
      await push(SettlementScreen(entry));
      await tester.enterText(find.byType(TextField).first, '800');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await capture('collection');
      await push(SettlementScreen(debt));
      await tap('Use full balance');
      await capture('payment');
      await root(index: 3, height: 1120);
      await capture('reports');
      await tap('To Pay');
      await capture('pay-report');
      await tap('To Receive');
      await tap('Collections');
      await capture('receive-report');
      await root(index: 4, height: 1080);
      await capture('profile');
      await tap('Appearance');
      await capture('theme');
      await push(const NameScreen());
      await capture('name');
      await push(BudgetScreen(month: monthOf(now)));
      await capture('budget');
      await push(const PinScreen(setup: true));
      await tap('4');
      await tap('3');
      await tap('1');
      await capture('pin');
      await push(const PinScreen());
      await capture('verify');
      await push(const BiometricScreen());
      await capture('biometric');
      await push(const ExportScreen());
      await capture('export');
      await push(const ExportScreen(csv: true));
      await capture('csv');
      await push(ImportScreen(sample()));
      await capture('import');
      await root(
        view: const ResultScreen(
          title: 'Backup restored',
          message: 'Your profile, transactions and budgets are ready.',
        ),
      );
      await capture('success');
      await root(
        view: const ResultScreen(
          error: true,
          title: 'Can’t open this backup',
          message:
              'Choose an original Daily Expense Tracker JSON file under 20 MB. Your current data hasn’t changed.',
          button: 'Go back',
        ),
      );
      await capture('error');
      await root(view: const WelcomeScreen());
      await capture('onboarding');
      await root(view: const SplashScreen());
      await capture('splash');
    }
    File(
      'docs/components.js',
    ).writeAsStringSync('const regions = ${jsonEncode(regions)};\n');
  }, timeout: const Timeout(Duration(minutes: 3)));
}
