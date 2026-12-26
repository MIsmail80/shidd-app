import 'package:material_ui/material_ui.dart';

import '../core/language_menu.dart';
import '../core/language_setting.dart';
import '../l10n/app_localizations.dart';
import 'exercise.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.language});

  final LanguageSetting language;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [LanguageMenu(setting: language)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.todayWorkout, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(l10n.workoutSummary, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          for (final (index, step) in defaultWorkout.indexed)
            Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('${index + 1}')),
                title: Text(step.kind.label(l10n)),
                trailing: Text(
                  step.target.label(l10n),
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
