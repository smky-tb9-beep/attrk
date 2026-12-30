import 'package:esan_ride/app.dart';
import 'package:esan_ride/call_flow.dart';
import 'package:esan_ride/demo_data.dart';
import 'package:esan_ride/models.dart';
import 'package:esan_ride/screens/driver_details_screen.dart';
import 'package:esan_ride/screens/driver_list_screen.dart';
import 'package:esan_ride/screens/report_sheet.dart';
import 'package:flutter/services.dart';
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

  Future<void> openFirstDriver(WidgetTester tester) async {
    useTallScreen(tester);
    await pumpScreen(
      tester,
      DriverListScreen(
        repository: repo,
        service: demoServices[0],
        locate: () async => demoStops[0].position,
      ),
    );
    await tester.tap(find.text('علی رضا'));
    await tester.pumpAndSettle();
  }

  /// Starts the app an hour after a call for [service].
  Future<void> startAfterCall(WidgetTester tester, String service) async {
    useTallScreen(tester);
    final driver = (await repo.listDrivers()).firstWhere((d) => d.id == 'd2');
    final past = DateTime.now().subtract(const Duration(hours: 1));
    final flow = CallFlow(repo, clock: () => past);
    await flow.call(driver, service);
    await flow.takeDueFollowUp();
    await tester.pumpWidget(EsanRideApp(repository: repo));
    await tester.pumpAndSettle();
  }

  testWidgets('details show the plate, and Call shows the demo message', (
    tester,
  ) async {
    await openFirstDriver(tester);
    expect(find.textContaining('DEMO-002'), findsOneWidget);
    expect(find.text('3 seats'), findsOneWidget);
    await tester.tap(find.text('Call driver'));
    await tester.pumpAndSettle();
    expect(find.text('Demo only'), findsOneWidget);
  });

  testWidgets('report needs a message and a valid phone', (tester) async {
    await openFirstDriver(tester);
    await tester.tap(find.text('Report a problem'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsOneWidget);
    expect(find.textContaining('Enter a mobile number'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'Rude');
    await tester.enterText(find.byType(TextFormField).at(1), '0300-1234567');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(find.textContaining('The admin will check it'), findsOneWidget);
    final c = (await repo.complaints()).first;
    expect((c.driverId, c.message, c.phone), ('d2', 'Rude', '03001234567'));
  });

  testWidgets('rating asks for a phone number', (tester) async {
    await startAfterCall(tester, rickshaw);
    expect(find.text('Did you get the ride?'), findsOneWidget);
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    expect(find.text('Your phone number'), findsNothing);
    await tester.tap(find.byTooltip('1 out of 5'));
    await tester.pumpAndSettle();
    expect(find.text('Your phone number'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter a mobile number'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).last, '03001234567');
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Did you get the ride?'), findsNothing);
    final d = (await repo.listDrivers()).firstWhere((d) => d.id == 'd2');
    expect(d.rating, lessThan(4.8));
  });

  testWidgets('skipping the rating needs no phone', (tester) async {
    await startAfterCall(tester, rickshaw);
    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Did you get the ride?'), findsNothing);
  });

  for (final code in [bike, car, bolan]) {
    testWidgets('$code asks "Did you get the ride?"', (tester) async {
      await startAfterCall(tester, code);
      expect(find.text('Did you get the ride?'), findsOneWidget);
    });
  }

  testWidgets('shifting asks "Did the job get done?"', (tester) async {
    await startAfterCall(tester, shifting);
    expect(find.text('Did the job get done?'), findsOneWidget);
  });

  testWidgets('details stop saying Live now after 5 minutes', (tester) async {
    useTallScreen(tester);
    final driver = (await repo.listDrivers()).firstWhere((d) => d.isLive);
    await pumpScreen(
      tester,
      DriverDetailsScreen(
        repository: repo,
        driver: driver.publicView(
          livePosition: driver.livePosition,
          lastSeen: DateTime.now().subtract(const Duration(minutes: 6)),
        ),
        service: demoServices[0],
        stops: const {},
      ),
    );
    expect(find.textContaining('Live now'), findsNothing);
    expect(find.textContaining('Usually at'), findsOneWidget);
  });

  testWidgets('Urdu: home, stop, list, details, call', (tester) async {
    SharedPreferences.setMockInitialValues({});
    useTallScreen(tester);
    // Location is off on this phone, so the stop picker appears.
    const channel = MethodChannel('flutter.baseflow.com/geolocator');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => false);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(EsanRideApp(repository: repo));
    await tester.pumpAndSettle();
    for (final text in [
      'رکشہ',
      'فوارہ چوک',
      'علی رضا',
      'ڈرائیور کو کال کریں',
    ]) {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }
    expect(find.text('صرف ڈیمو'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('phone numbers read left to right in Urdu', (tester) async {
    useTallScreen(tester);
    await pumpScreen(
      tester,
      Scaffold(
        body: ReportSheet(repository: repo, driverId: 'd2'),
      ),
      language: 'ur',
    );
    final phone = tester.widget<EditableText>(find.byType(EditableText).last);
    expect(phone.textDirection, TextDirection.ltr);
    await tester.tap(find.text('بھیجیں'));
    await tester.pumpAndSettle();
    expect(find.textContaining('\u20660300 1234567\u2069'), findsOneWidget);
  });
}
