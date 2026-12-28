import 'package:esan_ride/app.dart';
import 'package:esan_ride/models.dart';
import 'package:esan_ride/screens/admin_screen.dart';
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

  Future<void> tap(WidgetTester tester, String text) async {
    // The tab bar scrolls sideways.
    await tester.ensureVisible(find.text(text).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  testWidgets('switching a service off removes it from Home', (tester) async {
    useTallScreen(tester);
    await tester.pumpWidget(EsanRideApp(repository: repo));
    await tester.pumpAndSettle();
    expect(find.text('Home shifting'), findsOneWidget);
    await tap(tester, 'Admin access');
    await tap(tester, 'Services');
    await tap(tester, 'Home shifting');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Rickshaw'), findsOneWidget);
    expect(find.text('Home shifting'), findsNothing);
  });

  testWidgets('drivers tab shows status, and opens the form', (tester) async {
    useTallScreen(tester);
    await pumpScreen(tester, AdminScreen(repository: repo));
    expect(find.textContaining('Pending'), findsOneWidget);
    await tap(tester, 'نوید انجم');
    expect(find.text('Edit driver'), findsOneWidget);
  });

  testWidgets('adding a stop makes it selectable', (tester) async {
    useTallScreen(tester);
    await pumpScreen(tester, AdminScreen(repository: repo));
    await tap(tester, 'Stops');
    await tap(tester, 'Add stop');
    Finder field(String l) => find.widgetWithText(TextFormField, l);
    await tester.enterText(field('Name in Urdu'), 'نیا چوک');
    await tester.enterText(field('Name in English'), 'New Chowk');
    await tester.enterText(field('Latitude'), 'abc');
    await tester.enterText(field('Longitude'), '72.35');
    await tap(tester, 'Save');
    expect(find.text('Enter a number'), findsOneWidget);
    await tester.enterText(field('Latitude'), '33.76');
    await tap(tester, 'Save');
    expect(find.text('New Chowk'), findsOneWidget);
    expect((await repo.stops()).last.position.lat, 33.76);

    await tap(tester, 'Drivers');
    await tap(tester, 'Add driver');
    await tap(tester, 'Usual stop');
    expect(find.text('New Chowk'), findsWidgets);
  });

  testWidgets('resolving a complaint marks it resolved', (tester) async {
    useTallScreen(tester);
    await repo.reportDriver('d2', message: 'Late', phone: '03001234567');
    await repo.resolveComplaint('c0');
    await pumpScreen(tester, AdminScreen(repository: repo));
    await tap(tester, 'Complaints');
    expect(find.text('Late'), findsOneWidget);
    expect(find.text('Resolved'), findsOneWidget);
    await tap(tester, 'Mark resolved');
    expect(find.text('Mark resolved'), findsNothing);
    expect(find.text('Resolved'), findsNWidgets(2));
    expect((await repo.complaints()).every((c) => c.resolved), isTrue);
  });

  test('demo data has one pending driver', () async {
    final all = await repo.allDrivers();
    expect(all.where((d) => d.status == DriverStatus.pending).length, 1);
  });
}
