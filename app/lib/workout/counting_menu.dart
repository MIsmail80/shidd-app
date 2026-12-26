import 'package:material_ui/material_ui.dart';

import '../design/theme.dart';
import '../l10n/app_localizations.dart';
import 'workout_settings.dart';

/// Counting speed, and how long the countdown before it is.
class CountingMenu extends StatelessWidget {
  const CountingMenu({super.key, required this.settings});

  final WorkoutSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    Widget title(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(text, style: const TextStyle(color: AppColors.muted)),
    );
    Widget option(String text, bool selected, VoidCallback choose) =>
        MenuItemButton(
          leadingIcon: Icon(
            selected ? Icons.radio_button_checked : Icons.radio_button_off,
          ),
          onPressed: choose,
          child: Text(text),
        );

    return MenuAnchor(
      menuChildren: [
        title(l10n.pace),
        for (final pace in Pace.values)
          option(
            switch (pace) {
              Pace.slow => l10n.paceSlow,
              Pace.normal => l10n.paceNormal,
              Pace.fast => l10n.paceFast,
            },
            settings.pace == pace,
            () => settings.pace = pace,
          ),
        title(l10n.countdown),
        for (final seconds in WorkoutSettings.countdowns)
          option(
            '$seconds ${l10n.secondsUnit(seconds)}',
            settings.countdown == seconds,
            () => settings.countdown = seconds,
          ),
      ],
      builder: (context, menu, _) => IconButton(
        icon: const Icon(Icons.speed),
        tooltip: l10n.countingSettings,
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      ),
    );
  }
}
