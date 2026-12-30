import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models.dart';

/// How each service looks. Services added later get the plain look.
enum ServiceLook {
  ride(
    'assets/art/rickshaw.png',
    Color(0xFF3FAE83),
    Color(0xFFCDF1DF),
    Icons.bolt,
  ),
  bikeRide(
    'assets/art/bike.png',
    Color(0xFFE3C27A),
    Color(0xFFFBF0D3),
    Icons.two_wheeler,
  ),
  cargo(
    'assets/art/loader.png',
    Color(0xFF9BD3D6),
    Color(0xFFD3F1F4),
    Icons.inventory_2,
  ),
  moving(
    'assets/art/shifting.png',
    Color(0xFFB9D7A8),
    Color(0xFFE3F1D6),
    Icons.home,
  ),
  carRide(
    'assets/art/car.png',
    Color(0xFFC9B8DE),
    Color(0xFFEBDFF3),
    Icons.directions_car,
  ),
  van(
    'assets/art/bolan.png',
    Color(0xFFEBC0A2),
    Color(0xFFFDE3D3),
    Icons.airport_shuttle,
  ),
  plain(null, Color(0xFFD5E5DC), Color(0xFFEAF4EE), Icons.directions_car);

  const ServiceLook(this.art, this.border, this.tint, this.icon);
  final String? art;

  /// Shown on the badge, and in place of [art] when there is none.
  final IconData icon;
  final Color border, tint;

  static ServiceLook of(String? code) => switch (code) {
    rickshaw => ride,
    bike => bikeRide,
    loader => cargo,
    shifting => moving,
    car => carRide,
    bolan => van,
    _ => plain,
  };

  String? badge(AppLocalizations l) => switch (this) {
    ride => l.badgeRide,
    bikeRide => l.badgeBike,
    cargo => l.badgeCargo,
    moving => l.badgeMoving,
    carRide => l.badgeCar,
    van => l.badgeBolan,
    plain => null,
  };

  String? about(AppLocalizations l) => switch (this) {
    ride => l.aboutRide,
    bikeRide => l.aboutBike,
    cargo => l.aboutCargo,
    moving => l.aboutMoving,
    carRide => l.aboutCar,
    van => l.aboutBolan,
    plain => null,
  };
}
