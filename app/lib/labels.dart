import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'models.dart';

extension Labels on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  bool get _urdu => Localizations.localeOf(this).languageCode == 'ur';
  String serviceName(ServiceType s) => _urdu ? s.nameUr : s.nameEn;
  String stopName(Stop? s) =>
      s == null ? l10n.unknownStop : (_urdu ? s.nameUr : s.nameEn);

  /// Joins facts into one line. In Urdu each is isolated, or the text engine
  /// mixes the numbers of neighbours: "8 ft · 2 helpers" became "2 8 · ft".
  String joinFacts(Iterable<String> facts) => facts.map(_isolate).join(' · ');

  String _isolate(String s) => _urdu ? '\u2068$s\u2069' : s;

  String time(int minutes) => _isolate(
    TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(this),
  );

  String vehicleName(Object? type) => switch (type) {
    'pickup' => l10n.vehiclePickup,
    'shehzore' => l10n.vehicleShehzore,
    'truck' => l10n.vehicleTruck,
    _ => '$type',
  };

  /// The listing details of one service, ready to show.
  List<String> serviceDetails(DriverService s) {
    final d = s.details;
    return [
      if (d['seats'] != null) l10n.seats('${d['seats']}'),
      if (d['helmet'] == true) l10n.helmet,
      if (d['capacityKg'] != null) l10n.capacity('${d['capacityKg']}'),
      if (d['covered'] != null) d['covered'] ? l10n.covered : l10n.openBody,
      if (d['helper'] == true) l10n.helper,
      if (d['vehicleType'] != null) vehicleName(d['vehicleType']),
      if (d['size'] != null) '${d['size']}',
      if (d['helpers'] != null) l10n.helpersCount('${d['helpers']}'),
      if (d['packing'] == true) l10n.packing,
    ];
  }

  /// "Live now, updated 2 min ago" or "Usually at Fawara Chowk, 8:00 AM to…".
  String availability(Driver d, Map<String, Stop> stops) {
    if (!d.isLive) {
      return l10n.usuallyAt(
        stopName(stops[d.stopId]),
        time(d.startMinutes),
        time(d.endMinutes),
      );
    }
    final minutes = DateTime.now().difference(d.lastSeen!).inMinutes;
    final updated = minutes < 1
        ? l10n.updatedJustNow
        : l10n.updatedAgo('$minutes');
    return '${l10n.liveNow} · $updated';
  }
}
