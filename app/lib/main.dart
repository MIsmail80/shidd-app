import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'workout/home_screen.dart';

void main() => runApp(const WorkoutsApp());

class WorkoutsApp extends StatelessWidget {
  const WorkoutsApp({super.key, this.locale = const Locale('ar')});

  final Locale locale;

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFFD32027);
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(colorSchemeSeed: seed),
      darkTheme: ThemeData(colorSchemeSeed: seed, brightness: Brightness.dark),
      home: const HomeScreen(),
    );
  }
}
