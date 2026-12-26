#!/usr/bin/env bash
# Checks formatting, runs the analyzer and the tests.
set -euo pipefail
bash "$(dirname "$0")/fonts.sh"
cd "$(dirname "$0")/../app"
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-pub
flutter test --no-pub
