part of '../app.dart';

const appearances = {
  ThemeMode.system: 'Follow system',
  ThemeMode.light: 'Light mode',
  ThemeMode.dark: 'Dark mode',
};
const delays = {
  0: 'Immediately',
  60: 'After 1 minute',
  300: 'After 5 minutes',
  900: 'After 15 minutes',
};

Future<T?> choose<T>(
  BuildContext context,
  String title,
  Map<T, String> options,
  T value,
) => sheet<T>(
  context,
  Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Type.section),
      Space.gap,
      for (final item in options.entries)
        ListTile(
          title: Text(item.value),
          selected: item.key == value,
          trailing: item.key == value ? const Icon(LucideIcons.check) : null,
          onTap: () => Navigator.pop(context, item.key),
        ),
    ],
  ),
);

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final t = context.tracker, p = context.colors, prefs = t.prefs;
    final locked = prefs.pin != null;
    Future<bool> check() async =>
        await context.open<bool>(const PinScreen()) == true;
    Future<void> configure() async {
      if (locked && !await check()) return;
      if (context.mounted) await context.open(const PinScreen(setup: true));
    }

    Future<void> toggle() async {
      if (!locked) return configure();
      if (await check() && context.mounted) {
        await t.commit(
          context,
          settings: prefs.copy(disable: true),
          success: 'App lock disabled',
        );
      }
    }

    Future<void> fingerprint() async {
      if (!locked) {
        await configure();
        if (!context.mounted || t.prefs.pin == null) return;
      }
      if (prefs.biometric) {
        await t.commit(context, settings: prefs.copy(biometric: false));
      } else if (context.mounted) {
        await context.open(const BiometricScreen());
      }
    }

    Widget line(
      IconData icon,
      String label,
      VoidCallback? tap, {
      String? value,
      bool? enabled,
    }) => InkWell(
      onTap: tap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: p.muted),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Type.body),
                  if (value != null && context.compact)
                    Text(value, style: context.caption),
                ],
              ),
            ),
            if (value != null && !context.compact)
              Text(value, style: context.caption),
            if (enabled != null)
              SizedBox(
                height: 28,
                child: Switch(value: enabled, onChanged: (_) => tap?.call()),
              )
            else if (tap != null) ...[
              const SizedBox(width: 6),
              Icon(LucideIcons.chevronRight, size: 17, color: p.muted),
            ],
          ],
        ),
      ),
    );
    Widget group(String heading, List<Widget> rows) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Space.block,
        Text(heading, style: Type.section),
        const SizedBox(height: 10),
        Panel(
          padding: 0,
          Column(
            children: [
              for (final (i, row) in rows.indexed) ...[
                if (i > 0) const Divider(indent: 46),
                row,
              ],
            ],
          ),
        ),
      ],
    );
    return PageBody([
      const Text('Profile', style: Type.title),
      Space.gap,
      Panel(
        onTap: () => context.open(const NameScreen()),
        Row(
          children: [
            Avatar(t.book.name, size: 54),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.book.name, style: Type.section),
                  const SizedBox(height: 4),
                  Text(
                    'Edit profile',
                    style: Type.label.copyWith(color: p.accent),
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.pencil, size: 19, color: p.accent),
          ],
        ),
      ),
      group('Preferences', [
        line(LucideIcons.sunMoon, 'Appearance', () async {
          final next = await choose(
            context,
            'Appearance',
            appearances,
            prefs.theme,
          );
          if (next != null && context.mounted) {
            await t.commit(context, settings: prefs.copy(theme: next));
          }
        }, value: appearances[prefs.theme]),
        line(
          LucideIcons.wallet,
          'Monthly budget',
          () => context.open(BudgetScreen(month: monthOf(t.now))),
          value: shortMonth(t.now),
        ),
      ]),
      group('Security', [
        line(LucideIcons.lockKeyhole, 'App lock', toggle, enabled: locked),
        line(
          LucideIcons.keyRound,
          locked ? 'Change PIN' : 'Configure PIN',
          configure,
        ),
        line(
          LucideIcons.fingerprint,
          'Biometrics',
          fingerprint,
          enabled: prefs.biometric,
        ),
        line(LucideIcons.timer, 'Automatic lock', () async {
          if (!locked) {
            await configure();
            if (!context.mounted || t.prefs.pin == null) return;
          }
          final next = await choose(
            context,
            'Lock after leaving the app',
            delays,
            t.prefs.delay,
          );
          if (next != null && context.mounted) {
            await t.commit(context, settings: t.prefs.copy(delay: next));
          }
        }, value: locked ? delays[prefs.delay] : 'Off'),
      ]),
      group('Data management', [
        line(
          LucideIcons.download,
          'Export backup',
          () => context.open(const ExportScreen()),
        ),
        line(LucideIcons.upload, 'Import backup', () => importBackup(context)),
        line(
          LucideIcons.fileSpreadsheet,
          'Export CSV',
          () => context.open(const ExportScreen(csv: true)),
        ),
      ]),
      group('About', [
        for (final (title, icon, text) in [
          (
            'About the app',
            LucideIcons.info,
            'Daily Expense Tracker records expenses, payables and receivables in Indian rupees. Payments reduce your available budget and collections increase it. Expenses are tracked separately.',
          ),
          (
            'Privacy policy',
            LucideIcons.shieldCheck,
            'Your profile and financial records are saved locally. The app has no account, advertising or analytics service. Your device handles biometric checks.\n\nExports include personal information. Anyone with a copy can read it. Files you export or store with a cloud provider are controlled by that provider. Remove those copies separately.',
          ),
          (
            'Terms and conditions',
            LucideIcons.fileText,
            'This app is a personal record keeper. It does not send money, verify balances or contact other people. Check entries against your own records and keep a backup before changing devices.\n\nYou control the information you enter and the people you share exports with.',
          ),
        ])
          line(
            icon,
            title,
            () => context.open(
              SubPage(title, [
                Center(child: TileIcon(icon, p.accent, size: 64, round: true)),
                Space.block,
                Text(text, style: Type.body.copyWith(height: 1.65)),
                if (title == 'About the app')
                  TextButton(
                    onPressed: () => showLicensePage(
                      context: context,
                      applicationName: 'Daily Expense Tracker',
                      applicationVersion: '1.0.0',
                    ),
                    child: const Text('Open-source licenses'),
                  ),
              ]),
            ),
          ),
        line(LucideIcons.layers, 'App version', null, value: '1.0.0'),
      ]),
    ]);
  }
}

Future<void> importBackup(BuildContext context) async {
  final t = context.tracker;
  try {
    final raw = await t.device.pickBackup();
    if (raw == null || !context.mounted) return;
    final incoming = Ledger.restore(raw, t.now);
    await context.open(ImportScreen(incoming));
  } catch (_) {
    if (context.mounted) {
      await context.open(
        const ResultScreen(
          error: true,
          title: 'Can’t open this backup',
          message:
              'Choose an original Daily Expense Tracker JSON file under 20 MB. Your current data hasn’t changed.',
          button: 'Go back',
        ),
      );
    }
  }
}

class ImportScreen extends StatelessWidget {
  const ImportScreen(this.incoming, {super.key});
  final Ledger incoming;
  @override
  Widget build(BuildContext context) {
    final t = context.tracker, p = context.colors;
    return SubPage(
      'Import backup',
      [
        Center(
          child: TileIcon(LucideIcons.upload, p.accent, size: 64, round: true),
        ),
        Space.block,
        const Text('Review backup', style: Type.title),
        Space.gap,
        Panel(
          Column(
            children: [
              Pair('Profile', incoming.name),
              Pair('Transactions', '${incoming.entries.length}'),
              Pair('Budgets', '${incoming.budgets.length}'),
              Pair(
                'Settlements',
                '${incoming.entries.fold<int>(0, (n, e) => n + e.history.length)}',
              ),
            ],
          ),
        ),
        Space.block,
        Text(
          t.book.name.isEmpty
              ? 'Restore these records to this device?'
              : 'This replaces your profile, ${t.book.entries.length} transactions, settlement history and all budgets. Export your current data first if you want to keep it.',
          style: Type.body.copyWith(color: p.muted),
        ),
        Space.gap,
        const Text(
          'App lock and appearance settings will stay the same.',
          style: Type.label,
        ),
      ],
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Primary(
            t.book.name.isEmpty ? 'Restore backup' : 'Replace and import',
            () async {
              if (t.prefs.pin != null &&
                  await context.open<bool>(const PinScreen()) != true) {
                return;
              }
              if (context.mounted &&
                  await t.commit(context, data: incoming) &&
                  context.mounted) {
                t.navigate(0, filter: const Query());
                t.selectMonth(t.now);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ResultScreen(
                      title: 'Backup restored',
                      message:
                          'Your profile, transactions and budgets are ready.',
                    ),
                  ),
                );
              }
            },
            danger: t.book.name.isNotEmpty,
          ),
          Space.small,
          Secondary('Cancel', () => Navigator.pop(context)),
        ],
      ),
    );
  }
}

class ExportScreen extends StatelessWidget {
  const ExportScreen({super.key, this.csv = false});
  final bool csv;
  @override
  Widget build(BuildContext context) {
    final t = context.tracker, p = context.colors;
    final ext = csv ? 'csv' : 'json';
    final file = 'daily-expense-${DateFormat('yyyy-MM-dd').format(t.now)}.$ext';
    return SubPage(
      csv ? 'Export CSV' : 'Export backup',
      [
        Center(
          child: TileIcon(
            csv ? LucideIcons.fileSpreadsheet : LucideIcons.download,
            p.accent,
            size: 64,
            round: true,
          ),
        ),
        Space.block,
        Text(csv ? 'Spreadsheet export' : 'Save a backup', style: Type.title),
        Space.small,
        Text(
          csv
              ? 'Each transaction and settlement has a separate row. Match them by ID. CSV files can’t be restored as backups.'
              : 'Includes your profile name, monthly budgets, transactions and settlement history. PIN and biometric settings stay on this device.',
          style: Type.body.copyWith(color: p.muted),
        ),
        Space.block,
        Panel(
          Column(
            children: [
              Pair('File', file),
              Pair('Transactions', '${t.book.entries.length}'),
              Pair('Format', ext.toUpperCase()),
            ],
          ),
        ),
        Space.block,
        Text(
          'This file is unencrypted. Save it in a private location.',
          style: Type.label.copyWith(color: p.pay),
        ),
      ],
      bottom: Primary(csv ? 'Save CSV' : 'Save backup', () async {
        try {
          final saved = await t.device.export(
            file,
            csv ? t.book.csv() : t.book.export(),
          );
          if (saved && context.mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => ResultScreen(
                  title: kIsWeb
                      ? 'Download requested'
                      : csv
                      ? 'CSV saved'
                      : 'Backup saved',
                  message: kIsWeb
                      ? 'Check your browser downloads for $file.'
                      : '$file was saved to your chosen location.',
                ),
              ),
            );
          }
        } catch (_) {
          if (context.mounted) {
            context.open(
              const ResultScreen(
                error: true,
                title: 'Couldn’t save file',
                message: 'Check available space or choose another location.',
                button: 'Go back',
              ),
            );
          }
        }
      }),
    );
  }
}
