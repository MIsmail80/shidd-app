import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:workouts/core/device_features.dart';
import 'package:workouts/core/language_setting.dart';
import 'package:workouts/main.dart';
import 'package:workouts/workout/home_screen.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  Future<void> pumpApp(WidgetTester tester, {required Locale phone}) async {
    tester.view.physicalSize = const Size(1440, 3216);
    tester.view.devicePixelRatio = 3.5;
    tester.platformDispatcher.localesTestValue = [phone];
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      WorkoutsApp(language: await LanguageSetting.load()),
    );
    await tester.pumpAndSettle();
  }

  TextDirection direction(WidgetTester tester) =>
      Directionality.of(tester.element(find.byType(HomeScreen)));

  testWidgets('Arabic phone: seven exercises, right to left', (tester) async {
    await pumpApp(tester, phone: const Locale('ar', 'EG'));
    expect(find.byType(ListTile), findsNWidgets(7));
    expect(find.text('ضغط'), findsOneWidget);
    expect(find.text('60 ثانية'), findsOneWidget);
    expect(direction(tester), TextDirection.rtl);
  });

  testWidgets('English phone: seven exercises, left to right', (tester) async {
    await pumpApp(tester, phone: const Locale('en', 'US'));
    expect(find.byType(ListTile), findsNWidgets(7));
    expect(find.text('Push-ups'), findsOneWidget);
    expect(find.text('60 seconds'), findsOneWidget);
    expect(direction(tester), TextDirection.ltr);
  });

  testWidgets('any other phone language falls back to English', (tester) async {
    await pumpApp(tester, phone: const Locale('fr'));
    expect(find.text('Push-ups'), findsOneWidget);
  });

  testWidgets('picking a language switches the app and is remembered', (
    tester,
  ) async {
    await pumpApp(tester, phone: const Locale('en'));
    await tester.tap(find.byIcon(Icons.language));
    await tester.pumpAndSettle();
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
