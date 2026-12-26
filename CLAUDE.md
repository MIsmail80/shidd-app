# Shidd / شد حيلك

Personal workout assistant with strong, audible alarms. Flutter, Android first.
Setup, commands and project rules are in [README.md](README.md); the roadmap,
decisions and current status are in [docs/PLAN.md](docs/PLAN.md). Read both
before starting work, and update PLAN.md when a phase or decision changes.

- Flutter runs only inside the container; never install tools on the host:
  `docker compose -f .devcontainer/compose.yaml exec -T dev bash scripts/check.sh`
- `bash scripts/phone.sh` (Git Bash on Windows) builds, installs and opens the
  app on the USB-connected phone.
- In Git Bash, set `MSYS_NO_PATHCONV=1` when passing container paths.
- Import `package:material_ui/material_ui.dart`; `flutter/material.dart` is
  deprecated in this Flutter version.
- Every text goes in both `app_ar.arb` and `app_en.arb`, and every screen must
  work right to left and left to right.
- Keep the repository small: anything downloadable or generated stays out of Git.
