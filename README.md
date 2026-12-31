# Daily Expense Tracker

![Flutter SDK tested with 3.50.4](https://img.shields.io/badge/Flutter-3.50.4-02569B)
![Dart SDK tested with 3.14.4](https://img.shields.io/badge/Dart-3.14.4-0175C2)
`Android` · `iOS 15+` · `INR`

Track everyday spending, money you owe and money owed to you in one offline ledger. Daily Expense Tracker stores records on your phone and lets you follow a debt from its first entry to its last payment. No account, API key or backend service is required.

## Downloads

### 🤖 Android

**Production release: Coming Soon**

**[Download the latest Android test APK](https://github.com/abhi109427/Daily-Expense/releases/download/v1.0.0-preview-fee0674/Daily-Expense-Android.apk)**

- **Version:** 1.0.0 (build 1) · Prerelease
- **Published:** 31 December 2026
- **File:** APK · 55.6 MB (55,596,522 bytes)
- **Requires:** Android 7.0 (API 24) or later

> [!CAUTION]
> This preview is signed with an Android debug key. Use sample data only. For everyday use, wait for a production-signed release and download it only from this project's GitHub Releases.

Open the APK on your device. Android may ask you to allow installation from the browser or file manager you used. You can revoke that permission after installation.

[Release notes](https://github.com/abhi109427/Daily-Expense/releases/tag/v1.0.0-preview-fee0674) · [SHA-256 checksums](https://github.com/abhi109427/Daily-Expense/releases/download/v1.0.0-preview-fee0674/SHA256SUMS.txt) · [View all releases](https://github.com/abhi109427/Daily-Expense/releases)

### 📱 iOS

**iOS version: Coming Soon**

No verified App Store listing or public TestFlight invitation is available here. Public releases require App Store approval. TestFlight supports beta testing, Custom Apps are for designated organizations, and Ad Hoc builds require registered devices.

<details>
<summary>Developers · iOS Simulator for Mac</summary>

[Download the simulator ZIP](https://github.com/abhi109427/Daily-Expense/releases/download/v1.0.0-preview-fee0674/Daily-Expense-iOS-Simulator.zip). Unzip it, start an iPhone simulator in Xcode and drag `Runner.app` onto the simulator. This build cannot be installed on a physical iPhone.

</details>

## Table of contents

[Downloads](#downloads) · [Features](#features) · [Monthly budget](#monthly-budget) · [Screenshots](#screenshots) · [Quick start](#quick-start) · [Browser preview](#browser-preview) · [Builds](#builds)

[Technology](#technology) · [Architecture](#architecture) · [Project structure](#project-structure) · [Storage and backups](#storage-and-backups) · [Privacy and limitations](#privacy-and-limitations) · [Testing](#testing) · [Contributing](#contributing) · [License](#license)

## Features

On first launch, enter a display name or restore a JSON backup. Open **Home** for the selected month's summary and the five most recent transactions across months. Tap **+** to create an entry.

| Entry type | Example | How it works |
| --- | --- | --- |
| **Expense** | ₹350 for lunch | Choose one of nine categories. **Other** requires a description. Expenses appear in spending totals and category reports. |
| **To Pay** | A friend covered your ₹2,000 share of a trip | Enter their name. A ₹500 payment leaves ₹1,500 pending. Record the rest when paid. |
| **To Receive** | You lent someone ₹1,200 | Record each collection against that person's entry. The status changes from pending to partially received and then received. |

- **Transactions** — Search by person, description, amount, category or type. Combine date, category, type and status filters, then sort by date or amount. Open an entry to edit or delete it.
- **Payments and collections** — Review, correct or reverse individual installments. Each must fall between the original entry date and today and cannot exceed the outstanding amount. Deleting a debt also deletes its history.
- **Reports** — Explore 12 months of trends, a category breakdown of expenses and pending balances by person. Debt summaries group entries by creation month. Switch the trend from **Original amounts** to **Payments** or **Collections** to see when money changed hands.
- **Profile** — Edit your name, manage the current budget, choose light, dark or system appearance, configure App Lock and transfer data.

## Monthly budget

Each month has its own starting amount. After onboarding or unlocking, the app prompts for the current month's budget if it is unset. **Later** skips the prompt for that month. Set the amount from Home or Profile whenever you're ready.

**Available budget = starting budget − To Pay payments + To Receive collections**

Only recorded settlements change the available amount. Each installment counts in the month it happened, even if the debt began earlier. **Expenses are tracked separately.**

| April activity | Available budget | April expenses |
| --- | ---: | ---: |
| Set the starting amount | ₹20,000 | ₹0 |
| Add a ₹2,000 To Pay entry | ₹20,000 | ₹0 |
| Pay ₹500 toward that entry | ₹19,500 | ₹0 |
| Collect ₹1,000 on a March loan | ₹20,500 | ₹0 |
| Record a ₹350 lunch expense | ₹20,500 | ₹350 |

The usage meter divides payments by the starting amount plus collections. It shows zero when that sum is zero. Moving a payment to another month recalculates both months.

## Screenshots

These Flutter renders use the repository's sample ledger. Select an image to inspect it at full size.

| Transactions | New expense | Record a payment |
| :---: | :---: | :---: |
| ![Transaction list and filters](docs/screens/light-transactions.png) | ![Expense form with nine categories](docs/screens/light-add.png) | ![Payment form and outstanding balance](docs/screens/light-payment.png) |
| **Collection history** | **Reports** | **Profile** |
| ![Receivable with a partial collection](docs/screens/dark-details.png) | ![Spending trend and category chart](docs/screens/dark-reports.png) | ![Appearance, security and data settings](docs/screens/dark-profile.png) |

Open the [screen gallery](docs/index.html) or [design system](docs/system.html) locally in a browser to explore both themes. Some older captions use a previous budget calculation. The [monthly budget example](#monthly-budget) above follows the current code.

## Quick start

### Prerequisites

- **Git and Flutter** — Put Flutter on your PATH. The badges show the SDK versions used for local analysis and tests. [pubspec.yaml](pubspec.yaml) allows Dart 3.9 through versions below 4.0. The committed [lockfile](pubspec.lock) requires Flutter 3.47.0 or later and Dart `>=3.14.0 <4.0.0`.
- **Android** — Install the Android SDK and a compatible JDK, accept the SDK licenses and start an emulator or connect a phone. Android Studio can manage the SDK and emulator. The project targets Java 17. Gradle takes its SDK levels from Flutter. Flutter 3.50.4 uses minimum API 24 for this project.
- **iOS** — Use macOS with full Xcode, iOS platform support and an iOS 15+ simulator or device. Runner uses Swift Package Manager. This checkout has no Podfile. For a physical iPhone, open `ios/Runner.xcworkspace`, choose your development team and set a unique bundle identifier under **Signing & Capabilities**.

### Install and run

```bash
git clone https://github.com/abhi109427/Daily-Expense.git
cd Daily-Expense
flutter doctor -v
flutter pub get
flutter devices
flutter run
```

Choose the Android or iOS target when prompted. To select it explicitly, replace `DEVICE_ID` in `flutter run -d DEVICE_ID` with an identifier from `flutter devices`. The mobile entry point is [lib/main.dart](lib/main.dart).

## Browser preview

After installing dependencies, use the dedicated web entry point and Python 3 to run a disposable demo.

```bash
flutter build web --no-pub --no-web-resources-cdn --target tool/preview.dart --no-wasm-dry-run
python3 tool/preview.py
```

The local server opens a browser tab with sample data dated 23 December 2026. Choose **Start empty** to try onboarding or **Reset demo** to reload the sample. Refreshing clears changes. Biometrics are unavailable and exported files remain on disk. Use fictional data. Press Ctrl+C in the terminal to stop the server.

## Builds

Run the command for your target from the project root.

| Target | Command | Purpose |
| --- | --- | --- |
| Android APK | `flutter build apk --release` | Installable Android package |
| Android App Bundle | `flutter build appbundle --release` | Bundle for store distribution after configuring signing |
| iOS Simulator | `flutter build ios --simulator --debug` | Local simulator app on macOS |
| iOS device | `flutter build ios --release` | Device build with Xcode signing configured |

The [Android release configuration](android/app/build.gradle.kts) uses a debug key. Configure your own release signing before publishing. An iOS simulator build cannot run on an iPhone. For distribution, configure Apple signing and archive Runner in Xcode.

## Technology

Package versions below are the resolved versions in the lockfile.

| Technology | Purpose |
| --- | --- |
| Flutter and Dart | Mobile UI, lifecycle handling and ledger logic |
| Material 3, `material_ui` 1.14.0, `lucide_icons_flutter` 3.1.25, Inter | Shared components, themes, icons and typography |
| `ChangeNotifier`, `InheritedNotifier` | State changes and widget access to the tracker |
| `Navigator`, `MaterialPageRoute` | Secondary screens and detail views |
| Flutter `CustomPaint` | Trend and category charts drawn in the app |
| `intl` 0.20.3, `characters` 1.4.1 | Currency and date formatting, Unicode-aware length checks |
| Encrypted JSON file, `path_provider` 2.1.7 | Local persistence in the application support directory |
| `cryptography` 2.9.0, `flutter_secure_storage` 10.3.4 | Snapshot encryption, PIN verification and key storage |
| `local_auth` 3.0.4, `file_picker` 10.3.10 | Biometric prompts and file selection |
| `flutter_test`, `flutter_lints` 6.0.0 | Unit and widget tests, static analysis rules |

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

The mobile app uses the device adapter directly. Tests and the web demo supply in-memory alternatives. The PIN screen has its own overlay above the app navigator so the unlock controls can display tooltips while the underlying app is hidden.

## Project structure

Selected paths from the [repository](https://github.com/abhi109427/Daily-Expense).

```text
Daily-Expense/
├── android/             Android runner and Gradle configuration
├── ios/                 Runner workspace, entitlements and artwork
├── assets/fonts/        Inter and its font license
├── docs/                HTML guides and screenshots
├── lib/
│   ├── main.dart        Mobile entry point
│   ├── app.dart         Tracker, lifecycle and navigation
│   ├── data/            ledger.dart and device.dart
│   ├── design/          Theme tokens and shared widgets
│   └── screens/         Home, editor, details, reports, profile and access
├── test/                Tests and in-memory fixtures
├── tool/                Preview, sample data and artwork renderer
├── web/                 Browser preview host
├── pubspec.yaml         Dependencies and fonts
├── pubspec.lock         Resolved package versions
└── README.md
```

## Storage and backups

The app uses one encrypted file in the application support directory. On first launch, a missing `ledger.v1` initializes an empty ledger and default preferences. A save writes a temporary file, flushes it and renames it into place. There is no separate database server, table setup or migration command.

The diagram shows the logical objects in the snapshot. Amounts are stored as integer paise to preserve exact values.

```mermaid
erDiagram
    SNAPSHOT ||--|| LEDGER : contains
    SNAPSHOT ||--|| PREFERENCES : contains
    LEDGER ||--o{ ENTRY : stores
    LEDGER ||--o{ MONTHLY_LIMIT : "keys by YYYY-MM"
    ENTRY ||--o{ SETTLEMENT : records
```

The ledger holds a display name, a map of monthly starting amounts and a list of entries. Only debts have settlements. Pending balance is the original amount minus recorded installments. Profile names allow 40 visible characters, person names 60, and descriptions and settlement notes 160 each. Validation counts Unicode grapheme clusters so combined characters survive a backup round trip at the limit.

| Profile action | Contents and behavior |
| --- | --- |
| **Export backup** | JSON containing the name, budgets, entries and settlement histories. Device lock preferences stay on the device. |
| **Import backup** | Accepts the version 1 `daily-expense-tracker` format in INR. Files over 20,000,000 bytes are rejected. Review the validated data before confirming replacement. |
| **Export CSV** | Spreadsheet rows for transactions and settlements, linked by ID. CSV cannot restore a ledger. |

> [!WARNING]
> Import replaces the current ledger. Export a JSON backup first if you want to keep the existing records. **Both JSON and CSV exports are unencrypted.** Store them privately.

## Privacy and limitations

- The mobile snapshot uses AES-256-GCM with its key in platform secure storage. The optional six-digit PIN uses a salted PBKDF2 verifier. Biometric checks run on supported devices with enrolled biometrics.
- App Lock can activate immediately on pause or on return after 1, 5 or 15 minutes. The [Android manifest](android/app/src/main/AndroidManifest.xml) requests biometric access and disables Android backup.
- The 12-month trend window does not delete older entries. There is no automatic one-year purge or built-in cloud synchronization. Back up your records before uninstalling, clearing storage or changing phones.
- The app records INR transactions entered by the user. It cannot transfer money or verify bank balances.

## Testing

```bash
flutter analyze
flutter test
```

| Test file | Coverage |
| --- | --- |
| [ledger_test.dart](test/ledger_test.dart) | Amount validation, filters, settlement rules and Unicode backup round trips |
| [monthly_budget_test.dart](test/monthly_budget_test.dart) | Rollover, deferral, payment corrections and the locked startup flow |
| [collection_test.dart](test/collection_test.dart) | Partial collections, retries, duplicate taps, persistence and chart dates |
| [widget_test.dart](test/widget_test.dart) | Dashboard totals, transaction navigation and search state |

There is no dedicated integration test suite. On physical devices, check restart persistence, background locking, biometric cancellation, PIN fallback and file export and restore with sample data.

**Optional artwork regeneration** — `flutter test tool/render.dart` overwrites gallery images, launcher icons and launch images. Review the resulting changes before committing.

## Contributing

Fork the repository, create a branch and make a focused change. Add regression tests for changed behavior, run the checks above and open a pull request describing the change and how you verified it. Include screenshots for visible changes.

## License

No license has been specified yet.

The bundled Inter font has its own [SIL Open Font License](assets/fonts/OFL.txt).
