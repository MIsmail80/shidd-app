import 'package:material_ui/material_ui.dart';

import 'core/language_setting.dart';
import 'l10n/app_localizations.dart';
import 'workout/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(WorkoutsApp(language: await LanguageSetting.load()));
}

class WorkoutsApp extends StatelessWidget {
  const WorkoutsApp({super.key, required this.language});

  final LanguageSetting language;

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFFD32027);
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
        theme: ThemeData(colorSchemeSeed: seed),
        darkTheme: ThemeData(
          colorSchemeSeed: seed,
          brightness: Brightness.dark,
        ),
        home: HomeScreen(language: language),
      ),
    );
  }
}
