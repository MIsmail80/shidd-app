import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'language_setting.dart';

class LanguageMenu extends StatelessWidget {
  const LanguageMenu({super.key, required this.setting});

  final LanguageSetting setting;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Language names stay in their own language, so they are always readable.
    final options = <(Locale?, String)>[
      (null, l10n.languageSystem),
      (const Locale('ar'), 'العربية'),
      (const Locale('en'), 'English'),
    ];
    return MenuAnchor(
      menuChildren: [
        for (final (locale, name) in options)
          MenuItemButton(
            leadingIcon: Icon(
              setting.value == locale
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
            ),
            onPressed: () => setting.choose(locale),
            child: Text(name),
          ),
      ],
      builder: (context, menu, _) => IconButton(
        icon: const Icon(Icons.language),
        tooltip: l10n.language,
        onPressed: () => menu.isOpen ? menu.close() : menu.open(),
      ),
    );
  }
}
