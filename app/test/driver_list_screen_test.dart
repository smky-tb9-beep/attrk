import 'package:esan_ride/demo_data.dart';
import 'package:esan_ride/list_cache.dart';
import 'package:esan_ride/models.dart';
import 'package:esan_ride/screens/driver_list_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  late FlakyRepository repo;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repo = FlakyRepository();
  });

  Future<void> open(
    WidgetTester tester, {
    int service = 0,
    GeoPoint? at = const GeoPoint(33.7667, 72.3609),
    String language = 'en',
  }) => pumpScreen(
    tester,
    language: language,
    DriverListScreen(
      repository: repo,
      service: demoServices[service],
      locate: () async => at,
    ),
  );

  testWidgets('live card shows minutes; offline card shows stop and timings', (
    tester,
  ) async {
    useTallScreen(tester);
    await open(tester);
    expect(find.textContaining('Live now'), findsWidgets);
    expect(find.textContaining('min ago'), findsWidgets);
    expect(
      find.text('Usually at Fawara Chowk, 8:00 AM to 10:00 PM'),
      findsOneWidget,
    );
    expect(find.text('Near you'), findsOneWidget);
  });

  testWidgets('null location shows the stop picker, then the list', (
    tester,
  ) async {
    useTallScreen(tester);
    await open(tester, at: null);
    expect(find.textContaining('could not find your location'), findsOneWidget);
    expect(find.textContaining('Live now'), findsNothing);
    await tester.tap(find.text('Railway Station'));
    await tester.pumpAndSettle();
    expect(find.text('Near Railway Station'), findsOneWidget);
    expect(find.textContaining('Live now'), findsWidgets);
  });

  testWidgets('a throwing locate also shows the stop picker', (tester) async {
    await pumpScreen(
      tester,
      DriverListScreen(
        repository: repo,
        service: demoServices[0],
        locate: () async => throw Exception('gps'),
      ),
    );
    expect(find.textContaining('could not find your location'), findsOneWidget);
  });

  testWidgets(
    'loader and shifting show their filters; rickshaw and bike none',
    (tester) async {
      useTallScreen(tester);
      await open(tester);
      expect(find.byType(FilterChip), findsNothing);
      await open(tester, service: 1);
      expect(find.byType(DriverCard), findsNWidgets(4));
      expect(find.byType(FilterChip), findsNothing);
      await open(tester, service: 2);
      expect(
        find.widgetWithText(FilterChip, '1000 kg or more'),
        findsOneWidget,
      );
      expect(find.widgetWithText(FilterChip, 'Covered'), findsOneWidget);
      await open(tester, service: 3);
      expect(find.widgetWithText(FilterChip, 'Truck'), findsOneWidget);
      expect(find.widgetWithText(FilterChip, 'Packing'), findsOneWidget);
    },
  );

  testWidgets('no match shows a message and Clear filters', (tester) async {
    useTallScreen(tester);
    await open(tester, service: 3);
    expect(find.byType(DriverCard), findsNWidgets(3));
    await tester.tap(find.widgetWithText(FilterChip, 'Pickup'));
    await tester.pumpAndSettle();
    expect(find.byType(DriverCard), findsOneWidget);
    await tester.tap(find.widgetWithText(FilterChip, 'Packing'));
    await tester.pumpAndSettle();
    expect(find.text('No drivers found'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.byType(DriverCard), findsNWidgets(3));
  });

  testWidgets('error shows the saved list with its time, nobody live', (
    tester,
  ) async {
    useTallScreen(tester);
    await ListCache.save(await repo.listDrivers(), await repo.stops());
    repo.offline = true;
    await open(tester);
    expect(find.textContaining('Saved list from'), findsOneWidget);
    expect(find.byType(DriverCard), findsWidgets);
    expect(find.textContaining('Live now'), findsNothing);
  });

  testWidgets('error with no saved list shows Try again', (tester) async {
    useTallScreen(tester);
    repo.offline = true;
    await open(tester);
    expect(find.text('Try again'), findsOneWidget);
    repo.offline = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(DriverCard), findsWidgets);
  });

  testWidgets('refreshes after 60 seconds and stops after leaving', (
    tester,
  ) async {
    await open(tester);
    expect(repo.loads, 1);
    await tester.pump(const Duration(seconds: 61));
    await tester.pumpAndSettle();
    expect(repo.loads, 2);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(minutes: 3));
    expect(repo.loads, 2);
  });

  testWidgets('no overflow at 320 px, text scale 2, long Urdu name', (
    tester,
  ) async {
    useTallScreen(tester, width: 320);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await repo.saveDriver(
      Driver(
        id: '',
        stopId: 's1',
        name: 'صاحبزادہ محمد عبدالرحمان خان اٹکوی',
        phone: '03001234567',
        plate: 'DEMO-100',
        startMinutes: 0,
        endMinutes: 60,
        status: DriverStatus.approved,
        consentDate: DateTime(2026),
        services: const [
          DriverService(loader, {
            'capacityKg': 1000,
            'covered': true,
            'helper': true,
          }),
        ],
      ),
    );
    for (final language in ['en', 'ur']) {
      await open(tester, service: 2, language: language);
      expect(find.byType(DriverCard), findsNWidgets(6));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('map button is hidden without MAPS_API_KEY', (tester) async {
    await open(tester);
    expect(find.byTooltip('Map'), findsNothing);
  });

  testWidgets('map button is shown when mapsEnabled is true', (tester) async {
    await pumpScreen(
      tester,
      DriverListScreen(
        repository: repo,
        service: demoServices[0],
        locate: () async => demoStops[0].position,
        mapsEnabled: true,
      ),
    );
    expect(find.byTooltip('Map'), findsOneWidget);
  });

  testWidgets('a driver last heard from over 5 minutes ago is not live', (
    tester,
  ) async {
    useTallScreen(tester);
    repo = FlakyRepository(
      clock: () => DateTime.now().subtract(const Duration(minutes: 10)),
    );
    expect((await repo.listDrivers()).any((d) => d.isLive), isTrue);
    await open(tester);
    expect(find.byType(DriverCard), findsWidgets);
    expect(find.textContaining('Live now'), findsNothing);
  });

  testWidgets('reloads on app resume and on return from details', (
    tester,
  ) async {
    useTallScreen(tester);
    await open(tester);
    expect(repo.loads, 1);
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(s);
    }
    await tester.pumpAndSettle();
    expect(repo.loads, 2);
    await tester.tap(find.byType(DriverCard).first);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(repo.loads, 3);
  });

  testWidgets('after changing to a stop, Near you uses GPS again', (
    tester,
  ) async {
    useTallScreen(tester);
    await open(tester);
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Railway Station'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Near you'));
    await tester.pumpAndSettle();
    expect(find.text('Near you'), findsOneWidget);
    expect(find.byType(DriverCard), findsWidgets);
  });

  testWidgets('Urdu keeps sizes and times in reading order', (tester) async {
    useTallScreen(tester);
    await open(tester, service: 3, language: 'ur');
    // Each part is isolated, so "8 ft" and "2 helpers" cannot mix.
    expect(find.textContaining('\u20688 ft\u2069'), findsOneWidget);
    expect(find.textContaining('\u20688:00 AM\u2069'), findsOneWidget);
  });
}
