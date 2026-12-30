import 'package:esan_ride/app.dart';
import 'package:esan_ride/demo_repository.dart';
import 'package:esan_ride/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> start(WidgetTester tester, [DemoRepository? repo]) async {
    await tester.pumpWidget(
      EsanRideApp(key: UniqueKey(), repository: repo ?? DemoRepository()),
    );
    await tester.pumpAndSettle();
  }

  TextDirection direction(WidgetTester tester) =>
      Directionality.of(tester.element(find.byType(Scaffold)));

  testWidgets('starts in Urdu, right to left, with DEMO label and services', (
    tester,
  ) async {
    useTallScreen(tester);
    await start(tester);
    expect(direction(tester), TextDirection.rtl);
    expect(find.text('رکشہ'), findsOneWidget);
    expect(find.text('بائیک'), findsOneWidget);
    expect(find.text('کار'), findsOneWidget);
    expect(find.text('سوزوکی بولان (کیری ڈبہ)'), findsOneWidget);
    expect(find.text('لوڈر رکشہ'), findsOneWidget);
    expect(find.text('گھر کی شفٹنگ'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is Banner && w.message == 'DEMO'),
      findsOneWidget,
    );
  });

  testWidgets('switching to English changes text and direction, remembered', (
    tester,
  ) async {
    await start(tester);
    await tester.tap(find.text('اردو / EN'));
    await tester.pumpAndSettle();
    expect(find.text('Rickshaw'), findsOneWidget);
    expect(direction(tester), TextDirection.ltr);
    await start(tester);
    expect(find.text('Rickshaw'), findsOneWidget);
  });

  testWidgets('disabled service is not shown', (tester) async {
    final repo = DemoRepository();
    await repo.setServiceEnabled(loader, false);
    await start(tester, repo);
    expect(find.text('رکشہ'), findsOneWidget);
    expect(find.text('لوڈر رکشہ'), findsNothing);
  });
}
