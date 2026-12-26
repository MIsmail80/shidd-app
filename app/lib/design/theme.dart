import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The app's colours: black, with one strong red. Green is reserved for
/// commitment and good form, and is added when those features are built.
abstract final class AppColors {
  static const background = Color(0xFF0B0B0C);
  static const surface = Color(0xFF18191B);
  static const line = Color(0xFF3A3B3F);
  static const text = Color(0xFFF5F3EF);
  static const muted = Color(0xFFA3A5AA);
  static const red = Color(0xFFE0252C);
  static const redDeep = Color(0xFF6E0D12);
}

const redGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [AppColors.red, AppColors.redDeep],
);

/// Large numbers are the main visual element of every screen.
const bigNumber = TextStyle(
  fontFamily: 'Alexandria',
  color: AppColors.text,
  fontWeight: FontWeight.w700,
  height: 1,
  fontFeatures: [FontFeature.tabularFigures()],
);

ThemeData appTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    fontFamily: 'Alexandria',
    scaffoldBackgroundColor: AppColors.background,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: AppColors.red,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.red,
          onPrimary: AppColors.text,
          surface: AppColors.background,
          onSurface: AppColors.text,
          onSurfaceVariant: AppColors.muted,
        ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    ),
  );
  final text = base.textTheme;
  return base.copyWith(
    textTheme: text.copyWith(
      headlineSmall: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    ),
  );
}
