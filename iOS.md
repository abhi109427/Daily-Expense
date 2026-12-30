# Daily Expense Tracker for iPhone

This Flutter project targets iOS 15 and later. The app opens with an empty ledger on a new device. You can add your own entries or restore a backup. The sample ledger is used only in tests and previews.

## Run on a Mac

1. Install Flutter and full Xcode with iOS platform support. Open Xcode once to finish installing components. Follow [Flutter’s iOS setup guide](https://docs.flutter.dev/platform-integration/ios/setup) if you need a simulator or help setting up a phone. This project was prepared with Flutter 3.50.4 and Dart 3.14.4.
2. Extract the whole ZIP if you are using the download. Double-click **Open iOS.command** in the **tool** folder. You can also run `zsh "tool/Open iOS.command"` from the project directory in Terminal. This resolves dependencies, prepares the Flutter configuration and opens `ios/Runner.xcworkspace`. Keep the Flutter SDK installed.
3. In Xcode choose the **Runner** scheme and an iPhone simulator, then press **Run** (⌘R). Allow Xcode to finish resolving packages on the first build.
4. For a physical iPhone, connect the phone, select **Runner → Targets → Runner → Signing & Capabilities** and choose your Apple development team. Use a unique bundle identifier for your team and enable automatic signing. Select your iPhone as the destination and press **Run**. Follow the device prompts for trust and Developer Mode.

## Check the app

Tap the Home budget card, enter ₹20,000 and save it. Add ₹8,500 as an expense in the same month. Home should show ₹11,500 remaining. A separate To Pay or To Receive entry leaves that amount unchanged. Expenses higher than the budget appear as **Over budget**.

On a real device, check that entries survive a restart and test PIN unlock, biometric unlock, backup export and restore. Backups contain readable financial data, so store them privately.

This package contains source code. A signed build for distribution requires an Apple signing team and an archive prepared in Xcode.
