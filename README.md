# Daily Expense Tracker

A Flutter app for personal expenses, money owed and money due. The ledger starts empty. Each amount is stored in integer paise and displayed in Indian rupees. A user can keep the app entirely on one phone.

[Open the illustrated screen guide](docs/index.html) in a browser. Use the group buttons to follow a flow, switch between light and dark, and select any screen to inspect it. The gallery uses Flutter renders with a sample ledger. To try the controls and enter transactions, use the interactive preview or the mobile app.

[Explore the design system](docs/system.html) to compare 17 components in both themes, follow 11 user flows and inspect color, typography and spacing values. Each example links to the corresponding full screen.

## Interactive browser preview

Unzip `Daily-Expense-Tracker-Preview.zip` and open `Open Preview.command` on macOS. On any platform with Python 3.8 or newer, you can run `python3 preview.py` from the extracted folder. Leave the terminal open while using the preview. Press Control+C in the terminal to stop the local server.

The preview opens with example transactions dated relative to 23 December 2026. Try recording ₹500 against Rohan Mehta’s ₹2,000 balance, then check the remaining amount in Reports. Choose **Start empty** to try onboarding or **Reset demo** to restore the example ledger. Reloading clears changes. Use fictional data. The preview keeps data in memory and has no biometric access. Any files you explicitly export remain on your computer.

To rebuild the preview from this source tree, use the dedicated web entry point. The default `lib/main.dart` targets Android and iOS and uses device storage.

```sh
flutter pub get
flutter build web --no-pub --no-web-resources-cdn --target tool/preview.dart --no-wasm-dry-run
python3 tool/preview.py
```

## Run locally

The project was developed with Flutter 3.50.4 and Dart 3.14.4. Use the checked-in lockfile and a compatible Flutter SDK on your PATH.

```sh
flutter doctor -v
flutter pub get
flutter devices
flutter run
```

For Android, install the SDK and accept its licences through the usual Flutter setup. For iOS, use macOS with full Xcode, iOS platform support and an enabled Flutter iOS target. With iOS disabled, enable it with `flutter config --enable-ios` if desired. Select a team and a unique bundle identifier in the Runner target for device builds. Check Keychain Sharing and Face ID access on a real device.

```sh
dart analyze
flutter test
flutter test tool/render.dart
flutter build apk --release --target-platform android-arm64
```

The render test refreshes the gallery images and native launcher artwork. It uses the fixed clock and in-memory fixture in `test/fixture.dart`. It does not need a live account or write to the phone's ledger. The arm64 APK targets 64-bit ARM Android devices and uses the development signing key. Configure release signing and your own identifiers before distributing. Review the privacy and terms copy for your deployment.

## Using the app

1. Enter your display name or restore a backup. Set a monthly budget from Home or Profile. Home subtracts only expenses in the selected month. The recent list shows the latest five entries across months.
2. Use the central add action to record an expense, a payable or a receivable. Select one of nine categories. Other needs a reason. Payables and receivables require a person's name. Confirm the amount and date before saving.
3. Open a Home total to view its matching transactions. Use search and filters to narrow by text, dates, type, category and settlement status. Sort by date or amount. Open a row to edit, delete or review its history.
4. Open a debt to record a payment or collection. A partial settlement leaves the balance open. Clearing the balance completes it. Settlement history belongs to the original entry, so deleting that entry also removes its history.
5. Use Reports to compare the last twelve months and inspect a month. Expense breakdowns group spending by category. Debt reports distinguish entries by creation date from cash received or paid by settlement date. A collection this month can relate to a much older receivable.
6. Use Profile to manage appearance, name, budget, device access and data transfer. For a restorable copy, export JSON. CSV is for spreadsheet analysis. Import replaces the current ledger after validation and confirmation. Save an existing ledger first if you need to retain both.

## Design system

The brand uses a wallet and check mark. Teal identifies primary actions and selection. Text, icons and signs distinguish amounts even when colors are hard to tell apart. The add action sits at the center of the bottom navigation so it is reachable from any main page.

| Role | Light | Dark |
| --- | --- | --- |
| Canvas | #F6F8F9 | #101617 |
| Card | #FFFFFF | #1A2224 |
| Main text | #162329 | #F3F7F7 |
| Action | #006D64 | #69E0CA |
| Expense | #BF483E | #FF9990 |
| To pay | #A3590D | #F8BB6E |
| To receive | #087653 | #6CDBB0 |
| Budget panel | #075452 | #073F40 |

Inter uses tabular figures for amounts. The hierarchy uses 30/700 for major amounts, 26/700 for page titles, 17/700 for sections, 15/500 for body copy, 14/600 for labels and 12/500 for supporting text. Values are logical pixels and font weights. The bundled Inter font includes its licence.

Spacing follows 4, 8, 12, 16, 20, 24 and 32 logical pixels. Page insets narrow from 20 to 14 below 360 logical pixels. Icon tiles, fields, cards and the budget panel use corner radii of 12, 14, 18 and 22. The floating action uses a soft teal shadow with 5 pixels of vertical offset and a 14 pixel blur. Lucide icons support the visual labels.

## Implementation map

| Files under lib | Responsibility |
| --- | --- |
| main.dart, app.dart | Start the app, restore state, coordinate navigation, appearance and lifecycle locking. |
| design/tokens.dart | Material 3 themes, type, semantic colors and layout values. |
| design/components.dart | Shared surfaces, navigation elements, fields and transaction presentation. |
| data/ledger.dart | Amounts, immutable entries, settlements, validation, filtering, serialization and calculations. |
| data/device.dart | Device storage, authentication, backup file access and export. |
| screens/home.dart, transactions.dart | Monthly summaries, recent activity, search and filters. |
| screens/editor.dart, details.dart | Entry form, detail actions, settlement form and history. |
| screens/reports.dart | Month selection, chart drawing and breakdowns. |
| screens/profile.dart, access.dart | Preferences, data transfer, onboarding and access screens. |

When adding a transaction field, update the model, validation and import compatibility first. Route edits through the same ledger operations as new entries. Update the editor, detail rows, search and CSV projection together. Add a fixture and a round-trip test. For a new screen, use the shared theme and components, allow scrolling above the keyboard and check both themes with larger type. Add the preview to the renderer and the screen guide.

## Data and device checks

The app encrypts the local snapshot using AES-GCM with the key in platform secure storage. A six-digit PIN and compatible device biometrics are optional access controls. PIN verification uses a salted PBKDF2 derivation. **Exported JSON and CSV files are readable by anyone with file access.** Choose a private destination and remove unneeded copies. Keep a backup before uninstalling or clearing application storage.

Before release, exercise cold start, background lock, biometric cancellation and fallback, file selection, backup restoration and persistence after restart on physical Android and iOS devices. Check the smallest supported display, large accessibility text, both appearances and each platform keyboard. Widget tests use an in-memory device and cannot validate native permissions or hardware.

# Daily-Expense
