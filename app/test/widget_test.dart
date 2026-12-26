import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workouts/core/device_features.dart';
import 'package:workouts/main.dart';
import 'package:workouts/workout/home_screen.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester, Locale locale) async {
    tester.view.physicalSize = const Size(1440, 3216);
    tester.view.devicePixelRatio = 3.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(WorkoutsApp(locale: locale));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the seven exercises in Arabic, right to left', (
    tester,
  ) async {
    await pumpApp(tester, const Locale('ar'));

    expect(find.byType(ListTile), findsNWidgets(7));
    expect(find.text('ضغط'), findsOneWidget);
    expect(find.text('40 عدة'), findsNWidgets(2));
    expect(find.text('60 ثانية'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(HomeScreen))),
      TextDirection.rtl,
    );
  });

  testWidgets('can be shown in English', (tester) async {
    await pumpApp(tester, const Locale('en'));
    expect(find.text('Push-ups'), findsOneWidget);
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
