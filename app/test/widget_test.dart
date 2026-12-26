import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:workouts/core/device_features.dart';
import 'package:workouts/core/language_setting.dart';
import 'package:workouts/l10n/app_localizations.dart';
import 'package:workouts/main.dart';
import 'package:workouts/workout/home_screen.dart';
import 'package:workouts/workout/voice_command.dart';
import 'package:workouts/workout/workout_settings.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    required Locale phone,
    bool still = true,
  }) async {
    tester.view.physicalSize = const Size(1440, 3216);
    tester.view.devicePixelRatio = 3.5;
    tester.platformDispatcher.localesTestValue = [phone];
    if (still) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
    }
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      WorkoutsApp(
        language: await LanguageSetting.load(),
        settings: await WorkoutSettings.load(),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
  }

  final exerciseRows = find.byType(Hero, skipOffstage: false);

  TextDirection direction(WidgetTester tester) =>
      Directionality.of(tester.element(find.byType(HomeScreen)));

  testWidgets('Arabic phone: seven exercises, right to left', (tester) async {
    await pumpApp(tester, phone: const Locale('ar', 'EG'));
    expect(exerciseRows, findsNWidgets(7));
    expect(find.text('ضغط'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('ثانية'), 200);
    expect(find.text('60'), findsOneWidget);
    expect(direction(tester), TextDirection.rtl);
  });

  testWidgets('English phone: seven exercises, left to right', (tester) async {
    await pumpApp(tester, phone: const Locale('en', 'US'));
    expect(exerciseRows, findsNWidgets(7));
    expect(find.text('Push-ups'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('seconds'), 200);
    expect(find.text('60'), findsOneWidget);
    expect(direction(tester), TextDirection.ltr);
  });

  testWidgets('any other phone language falls back to English', (tester) async {
    await pumpApp(tester, phone: const Locale('fr'));
    expect(find.text('Push-ups'), findsOneWidget);
  });

  for (final code in ['ar', 'en']) {
    testWidgets('$code: an exercise opens and swipes to the next one', (
      tester,
    ) async {
      final l10n = lookupAppLocalizations(Locale(code));
      await pumpApp(tester, phone: Locale(code));
      await tester.tap(find.text(l10n.pushUps));
      await tester.pumpAndSettle();
      expect(find.text('1 / 7'), findsOneWidget);
      expect(find.text(l10n.pushUpsCues.split('\n').first), findsOneWidget);

      final towardsNext = code == 'ar' ? 400.0 : -400.0;
      await tester.fling(find.byType(PageView), Offset(towardsNext, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.text('2 / 7'), findsOneWidget);
      expect(find.text(l10n.squats), findsOneWidget);
    });
  }

  testWidgets('Start counts from zero to the target; pause and speed work', (
    tester,
  ) async {
    await pumpApp(tester, phone: const Locale('en'));
    await tester.tap(find.text('Push-ups'));
    await tester.pumpAndSettle();
    expect(find.text('40'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pump();
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Get ready'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.text('2'), findsOneWidget);

    // Stopping during the countdown goes back to the beginning.
    await tester.tap(find.text('Pause'));
    await tester.pump();
    expect(find.text('40'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 3010));
    await tester.pump();
    expect(find.text('0'), findsOneWidget);
    // A push-up takes 2.2 seconds.
    await tester.pump(const Duration(milliseconds: 2300));
    expect(find.text('1'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 4400));
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.text('Pause'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.speed));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fast'));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);
    expect((await WorkoutSettings.load()).pace, Pace.fast);

    await tester.tap(find.byIcon(Icons.speed));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5 seconds'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Resume'));
    await tester.pump();
    expect(find.text('5'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 5010));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1700));
    expect(find.text('4'), findsOneWidget);
    await tester.pump(const Duration(seconds: 70));
    await tester.pump();
    expect(find.text('40'), findsOneWidget);
    expect(find.text('Again'), findsOneWidget);
  });

  test('a voice command is reported once per sentence', () {
    final reader = VoiceCommandReader();
    VoiceCommand? hear(String text, {bool last = false}) =>
        reader.read((text: text, last: last));

    expect(hear('okay'), isNull);
    expect(hear('okay Start'), VoiceCommand.start);
    expect(hear('okay start now'), isNull);
    expect(hear('okay start now stop'), VoiceCommand.stop);
    expect(hear('Okay, start now. Stop.', last: true), isNull);
    expect(hear('stop'), VoiceCommand.stop);
    expect(hear('', last: true), isNull);
    expect(hear('restarted'), isNull);
  });

  testWidgets('animations run and stop cleanly', (tester) async {
    await pumpApp(tester, phone: const Locale('en'), still: false);
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('20'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('large text and a small screen still fit', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await pumpApp(tester, phone: const Locale('en'));
    tester.view.physicalSize = const Size(320 * 3.5, 568 * 3.5);
    await tester.pump();
    await tester.scrollUntilVisible(find.text('Push-ups'), 200);
    await tester.ensureVisible(find.text('Push-ups'));
    await tester.pump();
    await tester.tap(find.text('Push-ups'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 7'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('picking a language switches the app and is remembered', (
    tester,
  ) async {
    await pumpApp(tester, phone: const Locale('en'));
    await tester.tap(find.byIcon(Icons.language));
    await tester.pumpAndSettle();
    expect(find.byType(MenuItemButton), findsNWidgets(2));
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();

    expect(direction(tester), TextDirection.rtl);
    expect((await LanguageSetting.load()).value, const Locale('ar'));
  });

  test('every text exists in both Arabic and English', () {
    Set<String> keys(String code) {
      final file = File('lib/l10n/app_$code.arb').readAsStringSync();
      final json = jsonDecode(file) as Map<String, dynamic>;
      return json.keys.where((key) => !key.startsWith('@')).toSet();
    }

    expect(keys('ar'), keys('en'));
  });

  test('alarms are for phones only', () {
    bool check(TargetPlatform platform, {bool tv = false, bool web = false}) =>
        supportsAlarms(platform: platform, isTv: tv, isWeb: web);

    expect(check(TargetPlatform.android), isTrue);
    expect(check(TargetPlatform.iOS), isTrue);
    expect(check(TargetPlatform.android, tv: true), isFalse);
    expect(check(TargetPlatform.android, web: true), isFalse);
    expect(check(TargetPlatform.linux), isFalse);
  });
}
