#!/usr/bin/env bash
# Run on Windows, in Git Bash: builds the APK in the container, then installs
# and opens it on the phone connected by USB. Docker cannot see USB devices, so
# this uses a portable adb kept in .tools/ (nothing is installed on Windows).
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION=37.0.3
SHA1=7fea85bc18d0480bc81d3603952d666f49496e5a
ADB=.tools/platform-tools/adb.exe
if [ ! -x "$ADB" ]; then
  mkdir -p .tools
  curl -fsS -o .tools/pt.zip "https://dl.google.com/android/repository/platform-tools_r$VERSION-win.zip"
  echo "$SHA1  .tools/pt.zip" | sha1sum -c -
  powershell -NoProfile -Command "Expand-Archive -Force .tools/pt.zip .tools"
  rm .tools/pt.zip
fi

if ! "$ADB" get-state >/dev/null 2>&1; then
  "$ADB" devices
  echo "No phone ready: turn on USB debugging, connect it and accept the prompt." >&2
  exit 1
fi

docker compose -f .devcontainer/compose.yaml exec -T dev bash scripts/apk.sh
"$ADB" install -r dist/workouts.apk
PACKAGE=$(sed -n 's/.*applicationId = "\(.*\)".*/\1/p' app/android/app/build.gradle.kts)
"$ADB" shell am start -n "$PACKAGE/$(sed -n 's/.*namespace = "\(.*\)".*/\1/p' app/android/app/build.gradle.kts).MainActivity"
