#!/bin/zsh
set -eu
cd "$(dirname "$0")/.."

if [[ -z "${DEVELOPER_DIR:-}" && -d /Applications/Xcode.app/Contents/Developer ]]; then
  export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
fi
if ! xcrun --sdk iphoneos --show-sdk-path >/dev/null 2>&1; then
  echo "Install Xcode with iOS support and open it once to finish setup."
  echo "https://docs.flutter.dev/platform-integration/ios/setup"
  exit 1
fi

if ! command -v flutter >/dev/null; then
  sdk="${FLUTTER_ROOT:-}"
  if [[ -z "$sdk" && -f android/local.properties ]]; then
    sdk="$(sed -n 's/^flutter.sdk=//p' android/local.properties | head -1)"
  fi
  if [[ -z "$sdk" || ! -x "$sdk/bin/flutter" ]]; then
    echo "Install Flutter, add its bin directory to PATH, and run this launcher again."
    echo "https://docs.flutter.dev/install"
    exit 1
  fi
  export PATH="$sdk/bin:$PATH"
fi

# Use Flutter's default iOS support without changing the user's global settings.
export XDG_CONFIG_HOME="$PWD/.dart_tool/ios-config"
mkdir -p "$XDG_CONFIG_HOME"
flutter pub get
flutter build ios --config-only --debug --no-codesign --no-pub
echo "In Xcode choose the Runner scheme, select an iPhone or simulator and press Run."
open ios/Runner.xcworkspace
