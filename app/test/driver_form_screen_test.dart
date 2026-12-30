import 'package:esan_ride/models.dart';
import 'package:esan_ride/screens/driver_form_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  late FlakyRepository repo;
  setUp(() => repo = FlakyRepository());

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> open(WidgetTester tester, [Driver? driver]) async {
    useTallScreen(tester);
    await pumpScreen(
      tester,
      DriverFormScreen(repository: repo, driver: driver),
    );
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Future<void> fillRickshaw(WidgetTester tester) async {
    await tester.enterText(field('Name'), 'Test Driver');
    await tester.enterText(field('Phone'), '0300 1234567');
    await tester.enterText(field('Number plate'), 'DEMO-200');
    await tap(tester, 'Usual stop');
    await tap(tester, 'Civil Bazaar');
    await tap(tester, 'Rickshaw');
    await tester.enterText(field('Number of seats'), '۴');
  }

  testWidgets('new approved driver appears in the customer list', (
    tester,
  ) async {
    await open(tester);
    await fillRickshaw(tester);
    await tap(tester, 'Approved');
    await tap(tester, 'Signed consent date');
    await tap(tester, 'OK');
    await tap(tester, 'Save');
    expect(find.byType(DriverFormScreen), findsNothing);
    final d = (await repo.listDrivers()).singleWhere(
      (d) => d.name == 'Test Driver',
    );
    expect(d.phone, '03001234567');
    expect(d.stopId, 's4');
    expect(d.service(rickshaw)!.details['seats'], 4);
  });

  testWidgets('approving without consent shows an error, keeps typed data', (
    tester,
  ) async {
    await open(tester);
    await fillRickshaw(tester);
    await tap(tester, 'Approved');
    await tap(tester, 'Save');
    expect(find.textContaining('before approving'), findsOneWidget);
    expect(find.text('Test Driver'), findsOneWidget);
    expect(
      (await repo.allDrivers()).any((d) => d.name == 'Test Driver'),
      isFalse,
    );
  });

  testWidgets('form shows detail fields only for the ticked services', (
    tester,
  ) async {
    await open(tester);
    expect(field('Number of seats'), findsNothing);
    expect(field('Capacity (kg)'), findsNothing);
    await tap(tester, 'Loader rickshaw');
    expect(field('Capacity (kg)'), findsOneWidget);
    expect(field('Number of seats'), findsNothing);
    await tap(tester, 'Home shifting');
    expect(field('Areas covered'), findsOneWidget);
    await tap(tester, 'Loader rickshaw');
    expect(field('Capacity (kg)'), findsNothing);
  });

  testWidgets('a bike rider is saved with the helmet choice', (tester) async {
    await open(tester);
    await tester.enterText(field('Name'), 'Test Rider');
    await tester.enterText(field('Phone'), '0300 1234567');
    await tester.enterText(field('Number plate'), 'DEMO-201');
    await tap(tester, 'Usual stop');
    await tap(tester, 'Civil Bazaar');
    await tap(tester, 'Bike');
    expect(field('Number of seats'), findsNothing);
    await tap(tester, 'Passenger helmet available');
    await tap(tester, 'Save');
    final d = (await repo.allDrivers()).singleWhere(
      (d) => d.name == 'Test Rider',
    );
    expect(d.service(bike)!.details, {'helmet': true});
  });

  testWidgets('car and Bolan each ask for seats', (tester) async {
    await open(tester);
    await tap(tester, 'Cars');
    expect(field('Number of seats'), findsOneWidget);
    await tap(tester, 'Suzuki Bolan (Carry Daba)');
    expect(field('Number of seats'), findsNWidgets(2));
  });

  testWidgets('form needs name, phone, plate, stop and a service', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, 'Save');
    expect(find.text('Required'), findsNWidgets(3));
    expect(find.textContaining('Enter a mobile number'), findsOneWidget);
    expect(find.text('Choose at least one service'), findsOneWidget);
    expect((await repo.allDrivers()).length, 29);
  });

  testWidgets('editing keeps details, and hiding removes from the list', (
    tester,
  ) async {
    final before = (await repo.allDrivers()).firstWhere((d) => d.id == 'd16');
    await open(tester, before);
    expect(find.text('12 ft'), findsOneWidget);
    await tap(tester, 'Hidden');
    await tap(tester, 'Save');
    final after = (await repo.allDrivers()).firstWhere((d) => d.id == 'd16');
    expect(after.services.single.details, before.services.single.details);
    expect(after.consentDate, before.consentDate);
    expect((await repo.listDrivers()).any((d) => d.id == 'd16'), isFalse);
  });

  testWidgets('PIN of 5 digits is refused, 6 is saved', (tester) async {
    await open(tester, (await repo.allDrivers()).first);
    await tap(tester, 'Set login PIN');
    await tester.enterText(field('New PIN'), '12345');
    await tester.tap(find.widgetWithText(FilledButton, 'Save').last);
    await tester.pumpAndSettle();
    expect(find.text('PIN must be at least 6 digits'), findsOneWidget);
    await tester.enterText(field('New PIN'), '123456');
    await tester.tap(find.widgetWithText(FilledButton, 'Save').last);
    await tester.pumpAndSettle();
    expect(find.text('PIN saved'), findsOneWidget);
  });
}
