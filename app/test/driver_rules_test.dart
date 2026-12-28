import 'package:esan_ride/driver_rules.dart';
import 'package:esan_ride/models.dart';
import 'package:flutter_test/flutter_test.dart';

Driver driver(
  String id, {
  String stopId = 'near',
  bool live = false,
  GeoPoint? at,
}) => Driver(
  id: id,
  stopId: stopId,
  name: id,
  phone: '03001234567',
  plate: 'DEMO-1',
  startMinutes: 480,
  endMinutes: 1200,
  status: DriverStatus.approved,
  services: const [
    DriverService('rickshaw', {'seats': 3}),
  ],
  isLive: live,
  livePosition: at,
);

void main() {
  const here = GeoPoint(33.77, 72.36);
  const stops = {
    'near': Stop('near', 'قریب', 'Near', GeoPoint(33.771, 72.36)),
    'far': Stop('far', 'دور', 'Far', GeoPoint(33.80, 72.36)),
  };
  List<String> ids(List<Driver> d) =>
      sortDrivers(d, stops, here).map((d) => d.id).toList();

  test('live up to 5 minutes, not after', () {
    final now = DateTime(2026, 1, 1, 12);
    bool at(Duration d, {bool on = true}) =>
        isLive(available: on, lastSeen: now.subtract(d), now: now);
    expect(at(const Duration(minutes: 5)), isTrue);
    expect(at(const Duration(minutes: 5, seconds: 1)), isFalse);
    expect(at(Duration.zero, on: false), isFalse);
    expect(isLive(available: true, lastSeen: null, now: now), isFalse);
  });

  test('phone formats', () {
    for (final s in [
      '03001234567',
      '+92 300 1234567',
      '00923001234567',
      '0300-1234567',
      '۰۳۰۰۱۲۳۴۵۶۷',
    ]) {
      expect(normalizePhone(s), '03001234567', reason: s);
    }
    for (final s in ['', '12345', '0300123456', 'abc', '0300123456x7']) {
      expect(normalizePhone(s), isNull, reason: s);
    }
  });

  test('pin is at least 6 digits', () {
    expect(isValidPin('123456'), isTrue);
    expect(isValidPin('12345'), isFalse);
    expect(isValidPin('12345a'), isFalse);
  });

  test('live drivers come before nearer offline drivers', () {
    expect(
      ids([
        driver('offlineNear'),
        driver('live', live: true, at: const GeoPoint(33.9, 72.36)),
      ]),
      ['live', 'offlineNear'],
    );
  });

  test('offline driver uses his stop position', () {
    expect(ids([driver('b', stopId: 'far'), driver('a')]), ['a', 'b']);
  });

  test('driver with an unknown stop sorts last without throwing', () {
    expect(ids([driver('lost', stopId: 'gone'), driver('b', stopId: 'far')]), [
      'b',
      'lost',
    ]);
  });

  test('loader filter by capacity, covered, helper', () {
    const s = DriverService('loader', {
      'capacityKg': 500,
      'covered': true,
      'helper': false,
    });
    expect(matchesFilter(s, const DriverFilter(minCapacityKg: 500)), isTrue);
    expect(matchesFilter(s, const DriverFilter(minCapacityKg: 501)), isFalse);
    expect(matchesFilter(s, const DriverFilter(covered: true)), isTrue);
    expect(matchesFilter(s, const DriverFilter(covered: false)), isFalse);
    expect(matchesFilter(s, const DriverFilter(helper: true)), isFalse);
  });

  test('shifting filter by vehicle type, helpers, packing', () {
    const s = DriverService('shifting', {
      'vehicleType': 'truck',
      'helpers': 2,
      'packing': true,
    });
    expect(matchesFilter(s, const DriverFilter(vehicleType: 'truck')), isTrue);
    expect(
      matchesFilter(s, const DriverFilter(vehicleType: 'pickup')),
      isFalse,
    );
    expect(matchesFilter(s, const DriverFilter(minHelpers: 2)), isTrue);
    expect(matchesFilter(s, const DriverFilter(minHelpers: 3)), isFalse);
    expect(matchesFilter(s, const DriverFilter(packing: true)), isTrue);
  });

  test('empty filter matches all, a set filter rejects missing details', () {
    const s = DriverService('loader', {});
    expect(matchesFilter(s, const DriverFilter()), isTrue);
    expect(matchesFilter(s, const DriverFilter(minCapacityKg: 1)), isFalse);
  });
}
