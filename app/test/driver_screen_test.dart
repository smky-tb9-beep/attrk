import 'package:esan_ride/demo_data.dart';
import 'package:esan_ride/models.dart';
import 'package:esan_ride/screens/driver_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  late FlakyRepository repo;
  late DateTime now;
  setUp(() {
    now = DateTime.now();
    repo = FlakyRepository(clock: () => now);
  });

  Future<bool> live() async => (await repo.listDrivers())
      .firstWhere((d) => d.id == demoOwnDriverId)
      .isLive;

  bool switchedOn(WidgetTester tester) =>
      tester.widget<Switch>(find.byType(Switch)).value;

  Future<void> open(WidgetTester tester) async {
    useTallScreen(tester);
    await pumpScreen(tester, DriverScreen(repository: repo));
  }

  Future<void> toggle(WidgetTester tester) async {
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
  }

  testWidgets('Available makes the driver live, Busy removes it', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('Busy'), findsOneWidget);
    await toggle(tester);
    expect(find.text('Available'), findsOneWidget);
    expect(await live(), isTrue);
    await toggle(tester);
    expect(find.text('Busy'), findsOneWidget);
    expect(await live(), isFalse);
  });

  testWidgets('failed update says not visible and keeps the old position', (
    tester,
  ) async {
    await open(tester);
    repo.offline = true;
    await toggle(tester);
    expect(find.textContaining('Not visible to customers'), findsOneWidget);
    expect(switchedOn(tester), isFalse);
  });

  testWidgets('stays live while parked, and recovers after lost internet', (
    tester,
  ) async {
    await open(tester);
    await toggle(tester);
    now = now.add(const Duration(minutes: 4));
    await tester.pump(const Duration(minutes: 2));
    await tester.pumpAndSettle();
    now = now.add(const Duration(minutes: 4));
    expect(await live(), isTrue);

    repo.offline = true;
    await tester.pump(const Duration(minutes: 2));
    await tester.pumpAndSettle();
    expect(find.textContaining('Not visible to customers'), findsOneWidget);
    repo.offline = false;
    await tester.pump(const Duration(minutes: 2));
    await tester.pumpAndSettle();
    expect(find.textContaining('Not visible to customers'), findsNothing);
  });

  testWidgets('listing has no edit controls', (tester) async {
    await open(tester);
    expect(find.textContaining('DEMO-001'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.byIcon(Icons.edit), findsNothing);
  });

  testWidgets('a hidden driver is not told that customers see him', (
    tester,
  ) async {
    final own = (await repo.allDrivers()).firstWhere(
      (d) => d.id == demoOwnDriverId,
    );
    await repo.saveDriver(own.copyWith(status: DriverStatus.hidden));
    await open(tester);
    await toggle(tester);
    expect(find.text('Customers can see you live'), findsNothing);
    expect(find.textContaining('not approved'), findsOneWidget);
  });
}
