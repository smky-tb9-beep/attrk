import 'package:geolocator/geolocator.dart';

import 'models.dart';

const liveWindow = Duration(minutes: 5);

bool isLive({
  required bool available,
  required DateTime? lastSeen,
  required DateTime now,
}) => available && lastSeen != null && now.difference(lastSeen) <= liveWindow;

/// [d] as it should be shown at [now]: live status runs out on screen too.
Driver asOf(Driver d, DateTime now) =>
    isLive(available: d.isLive, lastSeen: d.lastSeen, now: now)
    ? d
    : d.publicView();

double distanceMeters(GeoPoint a, GeoPoint b) =>
    Geolocator.distanceBetween(a.lat, a.lng, b.lat, b.lng);

/// Infinite when the driver's stop is unknown.
double driverDistance(Driver d, Map<String, Stop> stops, GeoPoint from) {
  final at = d.livePosition ?? stops[d.stopId]?.position;
  return at == null ? double.infinity : distanceMeters(from, at);
}

/// Live drivers first, then nearest.
List<Driver> sortDrivers(
  List<Driver> drivers,
  Map<String, Stop> stops,
  GeoPoint from,
) => [...drivers]
  ..sort((a, b) {
    if (a.isLive != b.isLive) return a.isLive ? -1 : 1;
    return driverDistance(
      a,
      stops,
      from,
    ).compareTo(driverDistance(b, stops, from));
  });

class DriverFilter {
  const DriverFilter({
    this.minCapacityKg,
    this.minHelpers,
    this.covered,
    this.helper,
    this.packing,
    this.vehicleType,
  });
  final int? minCapacityKg, minHelpers;
  final bool? covered, helper, packing;
  final String? vehicleType;
}

bool matchesFilter(DriverService service, DriverFilter f) {
  final d = service.details;
  bool atLeast(String key, int? min) =>
      min == null || ((d[key] as num?) ?? 0) >= min;
  bool same(String key, Object? want) => want == null || d[key] == want;
  return atLeast('capacityKg', f.minCapacityKg) &&
      atLeast('helpers', f.minHelpers) &&
      same('covered', f.covered) &&
      same('helper', f.helper) &&
      same('packing', f.packing) &&
      same('vehicleType', f.vehicleType);
}

/// Urdu (۰-۹) and Arabic (٠-٩) digits become 0-9.
String latinDigits(String s) => s.replaceAllMapped(
  RegExp('[۰-۹٠-٩]'),
  (m) => '${m[0]!.codeUnitAt(0) & 0xF}',
);

/// A Pakistani mobile number as 03XXXXXXXXX, or null when invalid.
String? normalizePhone(String input) {
  final s = latinDigits(input)
      .replaceAll(RegExp(r'[\s\-()]'), '')
      .replaceFirst(RegExp(r'^(\+92|0092)'), '0');
  return RegExp(r'^03\d{9}$').hasMatch(s) ? s : null;
}

bool isValidPin(String pin) => RegExp(r'^\d{6,}$').hasMatch(pin);
