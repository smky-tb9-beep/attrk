import 'package:esan_ride/app.dart';
import 'package:esan_ride/call_history.dart';
import 'package:esan_ride/demo_data.dart';
import 'package:esan_ride/models.dart';
import 'package:esan_ride/screens/driver_details_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  late FlakyRepository repo;
  setUp(() {
    SharedPreferences.setMockInitialValues({'language': 'en'});
    repo = FlakyRepository();
  });

  Future<Driver> driver(String id) async =>
      (await repo.listDrivers()).firstWhere((d) => d.id == id);

  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(EsanRideApp(repository: repo));
    await tester.pumpAndSettle();
  }

  Future<void> openCalls(WidgetTester tester) async {
    useTallScreen(tester);
    await start(tester);
    await tester.tap(find.text('My calls'));
    await tester.pumpAndSettle();
  }

  testWidgets('home shows Bike; its details show the helmet and drawing', (
    tester,
  ) async {
    final bikeArt = find.image(const AssetImage('assets/art/bike.png'));
    useTallScreen(tester);
    await start(tester);
    expect(find.text('Quick rides for one passenger'), findsOneWidget);
    expect(bikeArt, findsOneWidget);
    expect(find.byIcon(Icons.two_wheeler), findsOneWidget);
    await pumpScreen(
      tester,
      DriverDetailsScreen(
        repository: repo,
        driver: await driver('d20'),
        service: demoServices[1],
        stops: const {},
      ),
    );
    expect(find.text('Bike details'), findsOneWidget);
    expect(find.text('Passenger helmet available'), findsOneWidget);
    expect(bikeArt, findsOneWidget);
  });

  testWidgets('home shows the car and Bolan; Bolan details', (tester) async {
    useTallScreen(tester);
    await start(tester);
    for (final name in ['car', 'bolan']) {
      expect(
        find.image(AssetImage('assets/art/$name.png')),
        findsOneWidget,
        reason: name,
      );
    }
    expect(find.text('Comfortable private rides'), findsOneWidget);
    await pumpScreen(
      tester,
      DriverDetailsScreen(
        repository: repo,
        driver: await driver('d27'),
        service: demoServices[5],
        stops: const {},
      ),
    );
    expect(find.text('Suzuki Bolan (Carry Daba) details'), findsOneWidget);
    expect(find.text('7 seats'), findsOneWidget);
  });

  testWidgets('My calls is empty at first', (tester) async {
    await openCalls(tester);
    expect(find.text('Drivers you call will appear here'), findsOneWidget);
  });

  testWidgets('calling a driver adds him to My calls, newest first, once', (
    tester,
  ) async {
    await CallHistory.add(await driver('d3'), demoServices[0]);
    await CallHistory.add(await driver('d2'), demoServices[0]);
    await CallHistory.add(await driver('d3'), demoServices[0]);
    final calls = await CallHistory.load();
    expect(calls.map((c) => c.driver.id), ['d3', 'd2']);
    expect(calls.first.driver.isLive, isFalse);

    useTallScreen(tester);
    await pumpScreen(
      tester,
      DriverDetailsScreen(
        repository: repo,
        driver: await driver('d5'),
        service: demoServices[0],
        stops: const {},
      ),
    );
    await tester.tap(find.text('Call driver'));
    await tester.pumpAndSettle();
    expect((await CallHistory.load()).first.driver.id, 'd5');
  });

  testWidgets('My calls opens the driver to call again', (tester) async {
    await CallHistory.add(await driver('d2'), demoServices[0]);
    await openCalls(tester);
    await tester.tap(find.text('علی رضا'));
    await tester.pumpAndSettle();
    expect(find.text('Rickshaw details'), findsOneWidget);
    expect(find.text('Call driver'), findsOneWidget);
  });

  testWidgets('a hidden driver cannot be called from My calls', (tester) async {
    await CallHistory.add(await driver('d2'), demoServices[0]);
    final d2 = (await repo.allDrivers()).firstWhere((d) => d.id == 'd2');
    await repo.saveDriver(d2.copyWith(status: DriverStatus.hidden));
    await openCalls(tester);
    expect(find.text('No longer listed'), findsOneWidget);
    await tester.tap(find.text('علی رضا'));
    await tester.pumpAndSettle();
    expect(find.text('Rickshaw details'), findsNothing);
  });

  testWidgets('My calls works without internet', (tester) async {
    await CallHistory.add(await driver('d2'), demoServices[0]);
    repo.offline = true;
    await openCalls(tester);
    expect(find.text('No longer listed'), findsNothing);
    await tester.tap(find.text('علی رضا'));
    await tester.pumpAndSettle();
    expect(find.text('Call driver'), findsOneWidget);
  });

  test('damaged call history is ignored', () async {
    SharedPreferences.setMockInitialValues({'call_history': '[{"x":1}]'});
    expect(await CallHistory.load(), isEmpty);
  });

  testWidgets('Profile changes the language', (tester) async {
    useTallScreen(tester);
    await start(tester);
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    expect(find.text('زبان'), findsOneWidget);
  });

  testWidgets('details show rating count, distance, fare note, no booking', (
    tester,
  ) async {
    useTallScreen(tester);
    await pumpScreen(
      tester,
      DriverDetailsScreen(
        repository: repo,
        driver: await driver('d2'),
        service: demoServices[0],
        stops: {for (final s in demoStops) s.id: s},
        meters: 420,
      ),
    );
    expect(find.text('Available now'), findsOneWidget);
    expect(find.textContaining('(5 ratings)'), findsOneWidget);
    expect(find.text('0.4 km away'), findsOneWidget);
    expect(find.textContaining('Agree the fare'), findsOneWidget);
    expect(find.textContaining('Book'), findsNothing);
  });

  testWidgets('Urdu details keep "8 ft" in reading order', (tester) async {
    useTallScreen(tester);
    await pumpScreen(
      tester,
      DriverDetailsScreen(
        repository: repo,
        driver: await driver('d17'),
        service: demoServices[3],
        stops: const {},
      ),
      language: 'ur',
    );
    expect(find.text('\u20688 ft\u2069'), findsOneWidget);
  });

  testWidgets('home, tabs and details fit 320 px at text scale 2', (
    tester,
  ) async {
    useTallScreen(tester, width: 320);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await CallHistory.add(await driver('d16'), demoServices[3]);
    for (final language in ['en', 'ur']) {
      SharedPreferences.setMockInitialValues({
        'language': language,
        'call_history': (await SharedPreferences.getInstance()).getString(
          'call_history',
        )!,
      });
      await tester.pumpWidget(EsanRideApp(key: UniqueKey(), repository: repo));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'home $language');
      for (final icon in [Icons.call_outlined, Icons.person_outline]) {
        await tester.tap(find.byIcon(icon));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$icon $language');
      }
      await pumpScreen(
        tester,
        DriverDetailsScreen(
          repository: repo,
          driver: await driver('d16'),
          service: demoServices[3],
          stops: {for (final s in demoStops) s.id: s},
          meters: 420,
        ),
        language: language,
      );
      expect(tester.takeException(), isNull, reason: 'details $language');
    }
  });
}
