import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'core/language_setting.dart';
import 'design/theme.dart';
import 'l10n/app_localizations.dart';
import 'workout/home_screen.dart';
import 'workout/workout_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Alexandria'], license);
  });
  runApp(
    WorkoutsApp(
      language: await LanguageSetting.load(),
      settings: await WorkoutSettings.load(),
    ),
  );
}

class WorkoutsApp extends StatelessWidget {
  const WorkoutsApp({
    super.key,
    required this.language,
    required this.settings,
  });

  final LanguageSetting language;
  final WorkoutSettings settings;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: language,
      builder: (context, locale, _) => MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: appTheme(),
        home: HomeScreen(language: language, settings: settings),
      ),
    );
  }
}
