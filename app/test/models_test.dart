import 'dart:convert';

import 'package:esan_ride/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final driver = Driver(
    id: 'd1',
    stopId: 's1',
    name: 'علی',
    phone: '03001234567',
    plate: 'DEMO-1',
    photoPath: '/a.jpg',
    startMinutes: 480,
    endMinutes: 1200,
    status: DriverStatus.approved,
    consentDate: DateTime.utc(2026, 12, 1),
    lastSeen: DateTime.utc(2026, 12, 2),
    services: const [
      DriverService('loader', {'capacityKg': 500, 'covered': true}),
    ],
    rating: 4.5,
    isLive: true,
    livePosition: const GeoPoint(33.7, 72.3),
  );

  test('Driver survives a JSON round trip', () {
    final json = jsonEncode(driver.toJson());
    final back = Driver.fromJson(jsonDecode(json) as Map<String, dynamic>);
    expect(jsonEncode(back.toJson()), json);
    expect(back.services.single.details['capacityKg'], 500);
    expect(back.livePosition!.lat, 33.7);
  });

  test('Stop survives a JSON round trip', () {
    const stop = Stop('s1', 'چوک', 'Chowk', GeoPoint(33.7, 72.3));
    expect(Stop.fromJson(stop.toJson()).toJson(), stop.toJson());
  });

  test('publicView drops consent and live data unless given', () {
    final view = driver.publicView();
    expect(view.consentDate, isNull);
    expect(view.isLive, isFalse);
    expect(view.livePosition, isNull);
    expect(view.lastSeen, isNull);
    expect(view.name, driver.name);
  });
}
