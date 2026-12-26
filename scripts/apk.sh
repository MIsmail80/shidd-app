#!/usr/bin/env bash
# Builds an arm64 release APK and copies it to dist/, ready for the phone.
set -euo pipefail
bash "$(dirname "$0")/fonts.sh"
cd "$(dirname "$0")/../app"
flutter build apk --release --target-platform android-arm64
mkdir -p ../dist
cp build/app/outputs/flutter-apk/app-release.apk ../dist/workouts.apk
ls -lh ../dist/workouts.apk
