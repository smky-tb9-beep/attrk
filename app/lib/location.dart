import 'package:geolocator/geolocator.dart';

import 'models.dart';

/// The phone's position, or null when it is off, refused or too slow.
Future<GeoPoint?> currentPosition() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }
    final p = await Geolocator.getCurrentPosition().timeout(
      const Duration(seconds: 10),
    );
    return GeoPoint(p.latitude, p.longitude);
  } catch (_) {
    return null;
  }
}
