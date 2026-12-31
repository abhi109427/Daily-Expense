<p align="center">
  <img src="docs/screens/brand.png" width="76" alt="Daily Expense Tracker wallet">
</p>

<h1 align="center">Daily Expense Tracker</h1>

<p align="center">
  See what you spent, what you owe and who owes you.<br>
  An offline Flutter ledger for Indian rupees, with no account required.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.50.4-02569B" alt="Tested with Flutter 3.50.4">
  <img src="https://img.shields.io/badge/Dart-3.14.4-0175C2" alt="Tested with Dart 3.14.4">
</p>

<p align="center">
  <a href="#downloads">Downloads</a> · <a href="#screenshots">Screenshots</a> · <a href="#quick-start">Quick start</a>
</p>

<details>
<summary>Contents</summary>

- [Downloads](#downloads) · [Android builds](#android-builds) · [iOS builds](#ios-builds)
- [Screenshots](#screenshots) · [Features](#features) · [Monthly budget](#monthly-budget)
- [Storage and backups](#storage-and-backups) · [Privacy and limitations](#privacy-and-limitations)
- [Quick start](#quick-start) · [Browser preview](#browser-preview) · [Builds](#builds) · [Troubleshooting](#troubleshooting)
- [Architecture](#architecture) · [Technology](#technology) · [Project structure](#project-structure)
- [Testing](#testing) · [Support and contributing](#support-and-contributing) · [License](#license)

</details>

## Downloads

<p align="center">
  <a href="https://github.com/abhi109427/Daily-Expense/releases/download/v1.0.0-preview-fee0674/Daily-Expense-Android.apk"><img src="https://img.shields.io/badge/Android-Download%20preview%20APK-08756B?style=for-the-badge&amp;logo=android&amp;logoColor=white" alt="Download the Android preview APK"></a>
  <a href="https://github.com/abhi109427/Daily-Expense/releases/download/v1.0.0-preview-fee0674/Daily-Expense-iOS-Simulator.zip"><img src="https://img.shields.io/badge/iOS-Simulator%20only-46565C?style=for-the-badge&amp;logo=apple&amp;logoColor=white" alt="Download the iOS Simulator ZIP for Mac"></a>
</p>

**[Android APK · 1.0.0 preview](https://github.com/abhi109427/Daily-Expense/releases/download/v1.0.0-preview-fee0674/Daily-Expense-Android.apk)** · Build 1 · 55.6 MB · Android 7.0+ · 31 Dec 2026

**Test with sample data only.** The APK uses a debug signing key. Wait for a production-signed release before entering personal financial records.

**[iOS Simulator ZIP](https://github.com/abhi109427/Daily-Expense/releases/download/v1.0.0-preview-fee0674/Daily-Expense-iOS-Simulator.zip)** · Requires Xcode on a Mac. No verified App Store or public TestFlight link is available for iPhone.

[Release notes](https://github.com/abhi109427/Daily-Expense/releases/tag/v1.0.0-preview-fee0674) · [Checksums](https://github.com/abhi109427/Daily-Expense/releases/download/v1.0.0-preview-fee0674/SHA256SUMS.txt) · [Releases](https://github.com/abhi109427/Daily-Expense/releases)

<details>
<summary>Verify and install the APK</summary>

Download the APK and checksum file from the same release. Run the command for your system in the download folder. Compare the full SHA-256 hash with the line for `Daily-Expense-Android.apk` in `SHA256SUMS.txt`. If they differ, discard the download.

**macOS**

```bash
shasum -a 256 Daily-Expense-Android.apk
```

**Linux**

```bash
sha256sum Daily-Expense-Android.apk
```

**Windows PowerShell**

```powershell
Get-FileHash .\Daily-Expense-Android.apk -Algorithm SHA256
```

Open the APK on your Android device. Android may ask you to allow installation from the browser or file manager you used. You can revoke that permission after installation.

</details>

<details>
<summary>Simulator setup and iOS distribution</summary>

Unzip the simulator download, start an iPhone simulator in Xcode and drag `Runner.app` onto it. This build cannot run on a physical iPhone.

- [App Store and Custom Apps](https://developer.apple.com/help/app-store-connect/manage-your-apps-availability/set-distribution-methods) cover public releases after review and private distribution to designated organizations.
- [TestFlight](https://developer.apple.com/testflight/) supports beta testing. [Ad Hoc distribution](https://developer.apple.com/help/account/devices/devices-overview/) requires registered devices.
- Regional alternatives such as [EU Web Distribution](https://developer.apple.com/support/web-distribution-eu/) require eligibility and authorization.

</details>

## Screenshots

Explore the dark theme with sample data. Select any screen to open it at full size.

<p align="center">
  <a href="docs/screens/dark-transactions.png"><img src="docs/screens/dark-transactions.png" width="244" alt="Transactions"></a>
  <a href="docs/screens/dark-add.png"><img src="docs/screens/dark-add.png" width="244" alt="New expense"></a>
  <a href="docs/screens/dark-payment.png"><img src="docs/screens/dark-payment.png" width="244" alt="Record payment"></a>
</p>

<p align="center"><em>Transactions · New expense · Record payment</em></p>

<details>
<summary>First launch and earlier budget screens</summary>

**Historical examples:** The Home and Monthly Budget images predate the current formula. Use the [worked example](#monthly-budget) to check balances.

<p align="center">
  <a href="docs/screens/dark-splash.png"><img src="docs/screens/dark-splash.png" width="244" alt="Launch"></a>
  <a href="docs/screens/dark-onboarding.png"><img src="docs/screens/dark-onboarding.png" width="244" alt="Welcome"></a>
  <a href="docs/screens/dark-name.png"><img src="docs/screens/dark-name.png" width="244" alt="Display name"></a>
</p>

<p align="center"><em>Launch · Welcome · Display name</em></p>

<p align="center">
  <a href="docs/screens/dark-empty.png"><img src="docs/screens/dark-empty.png" width="244" alt="Empty ledger"></a>
  <a href="docs/screens/dark-home.png"><img src="docs/screens/dark-home.png" width="244" alt="Home with the previous budget formula"></a>
  <a href="docs/screens/dark-budget.png"><img src="docs/screens/dark-budget.png" width="244" alt="Monthly budget before the calculation changed"></a>
</p>

<p align="center"><em>Empty ledger · Home (earlier version) · Monthly budget (earlier version)</em></p>

</details>

<details>
<summary>Search and editing</summary>

<p align="center">
  <a href="docs/screens/dark-search.png"><img src="docs/screens/dark-search.png" width="244" alt="Search"></a>
  <a href="docs/screens/dark-filter.png"><img src="docs/screens/dark-filter.png" width="244" alt="Filters"></a>
  <a href="docs/screens/dark-expense.png"><img src="docs/screens/dark-expense.png" width="244" alt="Expense details"></a>
</p>

<p align="center"><em>Search · Filters · Expense details</em></p>

<p align="center">
  <a href="docs/screens/dark-edit.png"><img src="docs/screens/dark-edit.png" width="244" alt="Edit entry"></a>
  <a href="docs/screens/dark-validation.png"><img src="docs/screens/dark-validation.png" width="244" alt="Validation"></a>
  <a href="docs/screens/dark-delete.png"><img src="docs/screens/dark-delete.png" width="244" alt="Delete confirmation"></a>
</p>

<p align="center"><em>Edit entry · Validation · Delete confirmation</em></p>

</details>

<details>
<summary>To Pay and To Receive</summary>

<p align="center">
  <a href="docs/screens/dark-pay.png"><img src="docs/screens/dark-pay.png" width="244" alt="New payable"></a>
  <a href="docs/screens/dark-payable.png"><img src="docs/screens/dark-payable.png" width="244" alt="Payable details"></a>
  <a href="docs/screens/dark-pay-report.png"><img src="docs/screens/dark-pay-report.png" width="244" alt="Payable report"></a>
</p>

<p align="center"><em>New payable · Payable details · Payable report</em></p>

<p align="center">
  <a href="docs/screens/dark-receive.png"><img src="docs/screens/dark-receive.png" width="244" alt="New receivable"></a>
  <a href="docs/screens/dark-details.png"><img src="docs/screens/dark-details.png" width="244" alt="Collection history"></a>
  <a href="docs/screens/dark-collection.png"><img src="docs/screens/dark-collection.png" width="244" alt="Record collection"></a>
</p>

<p align="center"><em>New receivable · Collection history · Record collection</em></p>

</details>

<details>
<summary>Reports and preferences</summary>

<p align="center">
  <a href="docs/screens/dark-reports.png"><img src="docs/screens/dark-reports.png" width="244" alt="Expense report"></a>
  <a href="docs/screens/dark-receive-report.png"><img src="docs/screens/dark-receive-report.png" width="244" alt="Receivable report"></a>
  <a href="docs/screens/dark-profile.png"><img src="docs/screens/dark-profile.png" width="244" alt="Profile"></a>
</p>

<p align="center"><em>Expense report · Receivable report · Profile</em></p>

<p align="center">
  <a href="docs/screens/dark-theme.png"><img src="docs/screens/dark-theme.png" width="244" alt="Appearance"></a>
  <a href="docs/screens/dark-pin.png"><img src="docs/screens/dark-pin.png" width="244" alt="Set PIN"></a>
  <a href="docs/screens/dark-verify.png"><img src="docs/screens/dark-verify.png" width="244" alt="Verify PIN"></a>
</p>

<p align="center"><em>Appearance · Set PIN · Verify PIN</em></p>

</details>

<details>
<summary>Device access and data transfer</summary>

<p align="center">
  <a href="docs/screens/dark-biometric.png"><img src="docs/screens/dark-biometric.png" width="244" alt="Biometrics"></a>
  <a href="docs/screens/dark-export.png"><img src="docs/screens/dark-export.png" width="244" alt="Export backup"></a>
  <a href="docs/screens/dark-import.png"><img src="docs/screens/dark-import.png" width="244" alt="Import backup"></a>
</p>

<p align="center"><em>Biometrics · Export backup · Import backup</em></p>

<p align="center">
  <a href="docs/screens/dark-csv.png"><img src="docs/screens/dark-csv.png" width="244" alt="CSV export"></a>
  <a href="docs/screens/dark-success.png"><img src="docs/screens/dark-success.png" width="244" alt="Confirmation"></a>
  <a href="docs/screens/dark-error.png"><img src="docs/screens/dark-error.png" width="244" alt="Error message"></a>
</p>

<p align="center"><em>CSV export · Confirmation · Error message</em></p>

</details>

For both themes, open the [screen gallery](docs/index.html) and [design system](docs/system.html) locally after cloning. Some captions still describe the previous budget calculation.

## Features

Start with a display name or restore a JSON backup. Home shows the selected month’s totals and the five most recent entries across all months. Tap a total to open the matching transactions.

### Expenses

Tap **+** to record a purchase. Choose one of nine categories and add a description when you select **Other**. A ₹350 lunch appears in spending totals and the Food breakdown.

### To Pay

If a friend covers your ₹2,000 share of a trip, add a **To Pay** entry in their name. A ₹500 payment leaves ₹1,500 pending. Paying the rest marks the entry **Paid**.

### To Receive

If you lend someone ₹1,200, add a **To Receive** entry. Record each collection against it. The status moves from pending to partially received and then received.

Both debt types keep a history. You can correct or reverse an installment. Each settlement must fall between the original entry date and today and cannot exceed the outstanding amount. Deleting the debt removes its history.

### Monthly budget

Each month has its own starting amount. After onboarding or unlocking, the app prompts for the current month's budget if it is unset. **Later** skips the prompt for that month. Set the amount from Home or Profile whenever you're ready.

**Available budget = starting budget − To Pay payments + To Receive collections**

**The budget tracks money exchanged to settle debts.** Creating a debt leaves the balance unchanged. Payments reduce it and collections increase it in the month money changes hands. Everyday purchases appear in the expense total and never reduce this balance.

| April activity | Available | Expenses |
| --- | ---: | ---: |
| Set the starting amount | ₹20,000 | ₹0 |
| Add a ₹2,000 To Pay entry | ₹20,000 | ₹0 |
| Pay ₹500 toward that entry | ₹19,500 | ₹0 |
| Collect ₹1,000 on a March loan | ₹20,500 | ₹0 |
| Record a ₹350 lunch expense | ₹20,500 | ₹350 |

The usage meter shows the share of the starting budget plus collections that went toward payments. It reads zero if the denominator is zero. Changing a settlement date across months updates both months.

### Reports and analytics

Explore the last 12 months of trends and compare expense categories. **By person** shows the current unpaid balance on debts created in the selected month. Choose **Payments** or **Collections** in the trend chart to include money exchanged that month on older debts.

### Transactions

Search by person, description, amount, category or type. Combine date, category, type and status filters, then sort by date or amount. Open an entry to review, edit or delete it.

### Profile and settings

Change your display name, edit the current budget, choose light, dark or system appearance, configure App Lock and manage backups.

## Storage and backups

Use **Profile → Export backup** before changing phones, clearing storage or replacing your records.

> [!WARNING]
> **Imports replace your ledger.** JSON backups and CSV exports are unencrypted. Anyone with a copy can read them.

- **Export backup** saves your name, monthly budgets, transactions and settlement histories as JSON.
- **Import backup** accepts version 1 INR backups up to 20,000,000 bytes. Review the records and confirm with your PIN if enabled. Your current appearance and App Lock settings stay in place.
- **Export CSV** creates spreadsheet rows for transactions and settlements. Match related rows by ID. Only JSON can restore a ledger.

<details>
<summary>How the mobile ledger is stored</summary>

The app uses one encrypted JSON snapshot in the application support directory. On first launch, a missing `ledger.v1` initializes an empty ledger and default preferences. A save writes a temporary file, flushes it and renames it into place. There is no separate database server, table setup or migration command.

The diagram shows the logical objects in the snapshot. Amounts are stored as integer paise to preserve exact values.

```mermaid
erDiagram
    SNAPSHOT ||--|| LEDGER : contains
    SNAPSHOT ||--|| PREFERENCES : contains
    LEDGER ||--o{ ENTRY : stores
    LEDGER ||--o{ MONTHLY_LIMIT : "keys by YYYY-MM"
    ENTRY ||--o{ SETTLEMENT : records
```

The ledger holds a display name, a map of monthly starting amounts and a list of entries. Its portable format identifier is `daily-expense-tracker`. Only debts have settlements. Pending balance is the original amount minus recorded installments.

Profile names allow 40 visible characters, person names 60, and descriptions and settlement notes 160 each. Validation counts Unicode grapheme clusters so combined characters survive a backup round trip at the limit.

</details>

## Privacy and limitations

- The mobile snapshot uses AES-256-GCM with its key in platform secure storage. The optional six-digit PIN uses a salted PBKDF2 verifier. Biometric checks run on supported devices with enrolled biometrics.
- App Lock can activate immediately on pause or on return after 1, 5 or 15 minutes. The [Android manifest](android/app/src/main/AndroidManifest.xml) requests biometric access and disables Android backup.
- The 12-month trend window does not delete older entries. There is no automatic one-year purge or built-in cloud synchronization.
- The app records INR transactions entered by the user. It cannot transfer money or verify bank balances.

## Quick start

### Prerequisites

- **Git and Flutter** — Put Flutter on your PATH. The badges show the SDK versions used for local analysis and tests. [pubspec.yaml](pubspec.yaml) allows Dart `>=3.9.0 <4.0.0`. The committed [lockfile](pubspec.lock) requires Flutter 3.47.0 or later and Dart `>=3.14.0 <4.0.0`.
- **Android** — Install the Android SDK and a compatible JDK, accept the SDK licenses and start an emulator or connect a phone. Android Studio can manage the SDK and emulator. The project targets Java 17. Gradle takes its SDK levels from Flutter. Flutter 3.50.4 uses minimum API 24 for this project.
- **iOS** — Use macOS with full Xcode, iOS platform support and an iOS 15+ simulator or device. Runner uses Swift Package Manager. This checkout has no Podfile. For a physical iPhone, open `ios/Runner.xcworkspace`, choose your development team and set a unique bundle identifier under **Signing & Capabilities**.

### Install and run

No API keys, backend services or environment files are required. From a terminal, run the following commands.

```bash
git clone https://github.com/abhi109427/Daily-Expense.git
cd Daily-Expense
flutter doctor -v
flutter pub get
flutter devices
flutter run
```

Choose the Android or iOS target when prompted. To select it explicitly, replace `DEVICE_ID` in `flutter run -d DEVICE_ID` with an identifier from `flutter devices`.

## Browser preview

After installing dependencies, use the web entry point and Python 3. The example uses Bash or Zsh. In PowerShell, put the build command on one line and omit the trailing backslashes.

```bash
flutter build web --no-pub \
  --no-web-resources-cdn \
  --target tool/preview.dart \
  --no-wasm-dry-run
python3 tool/preview.py
```

The local server opens a browser tab with sample data dated 23 December 2026. Choose **Start empty** to try onboarding or **Reset demo** to reload the sample. Refreshing clears changes. Biometrics are unavailable and exported files remain on disk. Use fictional data. Press Ctrl+C in the terminal to stop the server.

## Builds

### Android builds

Run the command for the format you need from the project root.

```bash
flutter build apk --release
flutter build appbundle --release
```

- **Installable APK** — `build/app/outputs/flutter-apk/app-release.apk`
- **App bundle for store submission** — `build/app/outputs/bundle/release/app-release.aab`

Both commands use the [release configuration](android/app/build.gradle.kts), which currently selects the debug key. Configure production signing before publishing.

### iOS builds

On macOS, build for a simulator or a provisioned iPhone.

```bash
flutter build ios --simulator --debug
flutter build ios --release
```

The simulator app is written to `build/ios/iphonesimulator/Runner.app`. The second command requires device signing. To distribute the app, configure the Runner target and archive it in Xcode.

## Troubleshooting

- **No device listed** — Start the emulator or simulator, or connect and authorize your phone. Run `flutter doctor -v` and `flutter devices` again.
- **Dependency resolution fails** — Check `flutter --version` against the [locked SDK requirements](#prerequisites) before changing package versions.
- **Preview files missing** — Run the [web build](#browser-preview) with `tool/preview.dart` before starting the Python server.
- **Backup rejected** — Choose an original version 1 JSON export. Check the file size and make sure its dates are valid for the device clock. CSV exports cannot restore a ledger.
- **Saved records will not open** — Unlock the device and retry. Avoid clearing app storage. The encrypted snapshot needs its original key. A separate JSON backup can restore the exported records.

## Architecture

[ExpenseApp and Tracker](lib/app.dart) coordinate startup, tab selection, month changes and locking. Screens use shared components and request changes through the tracker. The [ledger](lib/data/ledger.dart) validates entries and produces updated data. On commit, the tracker waits for [Device](lib/data/device.dart) to save the snapshot before publishing the new state to widgets.

```mermaid
flowchart TD
    UI[Flutter screens] -->|User actions| T[Tracker]
    T -->|Notify listeners| UI
    T --> L[Ledger and monthly calculations]
    T -->|Load and save| D[Device]
    D --> F[Encrypted ledger.v1]
    D --> K[Platform secure storage]
    D --> A[Biometrics and file picker]
```

The tracker calls the device adapter directly, without a separate repository layer. A failed save leaves the previous in-memory snapshot in place. Tests and the web demo supply in-memory alternatives. The PIN screen has its own overlay above the app navigator so the unlock controls can display tooltips while the underlying app is hidden.

## Technology

| Responsibility | Implementation |
| --- | --- |
| Interface | Flutter, Dart, Material 3, Inter and Lucide icons |
| State | `ChangeNotifier` and `InheritedNotifier` |
| Navigation | `Navigator` and `MaterialPageRoute` |
| Trend bars | `AnimatedContainer` widgets in a row |
| Category ring | `CustomPaint` with a custom painter |
| Local data | Encrypted file and platform secure storage |

<details>
<summary>Package versions and responsibilities</summary>

Versions from [pubspec.lock](pubspec.lock).

- **Interface** — `material_ui` 1.14.0 and `lucide_icons_flutter` 3.1.25.
- **Formatting and validation** — `intl` 0.20.3 and `characters` 1.4.1.
- **File locations and imports** — `path_provider` 2.1.7 and `file_picker` 10.3.10.
- **Encryption and key storage** — `cryptography` 2.9.0 and `flutter_secure_storage` 10.3.4.
- **Biometrics** — `local_auth` 3.0.4.
- **Testing and analysis** — the Flutter SDK’s `flutter_test` and `flutter_lints` 6.0.0.

</details>

## Project structure

The mobile entry point is [main.dart](lib/main.dart). Start in [screens](lib/screens/) for a user flow, [design](lib/design/) for shared widgets or [data](lib/data/) for ledger rules and storage.

```text
Daily-Expense/
├── android/
├── ios/
├── assets/fonts/
├── docs/screens/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── data/
│   ├── design/
│   └── screens/
├── test/
├── tool/
├── web/
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

## Testing

```bash
flutter analyze
flutter test
```

- [Ledger tests](test/ledger_test.dart) cover amounts, filters, settlements and Unicode backup round trips.
- [Budget tests](test/monthly_budget_test.dart) cover month rollover, deferral, payment corrections and locked startup.
- [Collection tests](test/collection_test.dart) cover partial collections, retries, duplicate taps, persistence and chart dates.
- [Widget tests](test/widget_test.dart) cover dashboard totals, navigation and search state.

There is no dedicated integration test suite. On physical devices, check restart persistence, background locking, biometric cancellation, PIN fallback and file export and restore with sample data.

**Optional artwork regeneration** — `flutter test tool/render.dart` overwrites gallery images, launcher icons and launch images. Review the resulting changes before committing.

## Support and contributing

Search [GitHub Issues](https://github.com/abhi109427/Daily-Expense/issues) before reporting a bug. Include the app version, device and OS, steps to reproduce, and expected and actual results. Use fictional amounts and names. Keep personal backups, PINs and sensitive security details out of public reports.

To propose a change, fork the [repository](https://github.com/abhi109427/Daily-Expense) and create a branch. Add a regression test when changing ledger behavior, run the [checks](#testing) and describe the results in your pull request. Include screenshots with sample data for interface changes.

## License

No license has been specified yet.

The bundled Inter font has its own [SIL Open Font License](assets/fonts/OFL.txt).
