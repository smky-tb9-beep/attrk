import 'demo_data.dart';
import 'driver_rules.dart' as rules;
import 'models.dart';
import 'repository.dart';

typedef _Presence = ({bool available, DateTime lastSeen, GeoPoint position});

/// Made-up data held in memory. Resets when the app restarts.
class DemoRepository implements Repository {
  DemoRepository({DateTime Function()? clock}) : _now = clock ?? DateTime.now {
    for (final d in _drivers) {
      if (d.rating != null) {
        _ratings[d.id] = List.filled(5, d.rating!, growable: true);
      }
    }
    _complaints.add(
      Complaint(
        id: 'c0',
        driverId: 'd5',
        phone: '03000000000',
        message: 'ڈرائیور نے فون نہیں اٹھایا',
        createdAt: _now().subtract(const Duration(hours: 3)),
      ),
    );
  }

  final DateTime Function() _now;
  final _services = [...demoServices];
  final _stops = [...demoStops];
  final _drivers = demoDrivers();
  final _presence = <String, _Presence>{};
  final _ratings = <String, List<double>>{};
  final _calls = <String, String>{};
  final _complaints = <Complaint>[];
  var _nextId = 100;

  String _newId(String prefix) => '$prefix${_nextId++}';

  String _phone(String? input) =>
      rules.normalizePhone(input ?? '') ??
      (throw const ValidationException('invalid_phone'));

  @override
  bool get isDemo => true;

  @override
  Future<List<ServiceType>> services({bool includeDisabled = false}) async => [
    for (final s in _services)
      if (includeDisabled || s.enabled) s,
  ];

  @override
  Future<List<Stop>> stops() async => [..._stops];

  @override
  Future<List<Driver>> listDrivers() async {
    _refreshDemoDrivers();
    final enabled = {for (final s in await services()) s.code};
    return [
      for (final d in _drivers)
        if (d.status == DriverStatus.approved &&
            d.services.any((s) => enabled.contains(s.code)))
          _public(d, enabled),
    ];
  }

  /// Keeps the made-up live drivers live, so the demo never goes stale.
  void _refreshDemoDrivers() {
    for (final (i, id) in demoLiveIds.indexed) {
      final d = _drivers.firstWhere((d) => d.id == id);
      final at = _stops.firstWhere((s) => s.id == d.stopId).position;
      _presence[id] = (
        available: true,
        lastSeen: _now().subtract(Duration(minutes: i % 4)),
        position: GeoPoint(at.lat + 0.0006 * (i % 3), at.lng + 0.0004 * i),
      );
    }
  }

  Driver _public(Driver d, Set<String> enabled) {
    final p = _presence[d.id];
    final live =
        p != null &&
        rules.isLive(available: p.available, lastSeen: p.lastSeen, now: _now());
    final ratings = _ratings[d.id];
    return d.publicView(
      services: [
        for (final s in d.services)
          if (enabled.contains(s.code)) s,
      ],
      rating: ratings == null
          ? null
          : ratings.reduce((a, b) => a + b) / ratings.length,
      ratingCount: ratings?.length ?? 0,
      livePosition: live ? p.position : null,
      lastSeen: live ? p.lastSeen : null,
    );
  }

  @override
  Future<String> logCall(String driverId, String serviceCode) async {
    final id = _newId('call');
    _calls[id] = driverId;
    return id;
  }

  @override
  Future<void> submitFeedback(
    String callId, {
    required bool gotRide,
    int? rating,
    String? comment,
    String? phone,
  }) async {
    if (rating == null) return;
    _phone(phone);
    final driverId = _calls[callId];
    // A call made before the demo restarted is no longer known.
    if (driverId == null) return;
    _ratings.putIfAbsent(driverId, () => []).add(rating.toDouble());
  }

  @override
  Future<void> reportDriver(
    String driverId, {
    required String message,
    required String phone,
  }) async {
    _complaints.insert(
      0,
      Complaint(
        id: _newId('c'),
        driverId: driverId,
        phone: _phone(phone),
        message: message,
        createdAt: _now(),
      ),
    );
  }

  @override
  Future<Driver> ownListing() async {
    final d = _drivers.firstWhere((d) => d.id == demoOwnDriverId);
    return _public(d, {for (final s in d.services) s.code});
  }

  @override
  Future<void> setAvailability(bool available, GeoPoint? position) async {
    if (!available) {
      _presence.remove(demoOwnDriverId);
      return;
    }
    if (position == null) throw const ValidationException('position_required');
    _presence[demoOwnDriverId] = (
      available: true,
      lastSeen: _now(),
      position: position,
    );
  }

  @override
  Future<List<Driver>> allDrivers() async => [..._drivers];

  @override
  Future<void> saveDriver(Driver driver) async {
    final phone = _phone(driver.phone);
    if (driver.status == DriverStatus.approved && driver.consentDate == null) {
      throw const ValidationException('consent_required');
    }
    final i = _drivers.indexWhere((d) => d.id == driver.id);
    if (i < 0) {
      _drivers.add(driver.copyWith(id: _newId('d'), phone: phone));
    } else {
      _drivers[i] = driver.copyWith(phone: phone);
    }
  }

  @override
  Future<void> setDriverPin(String driverId, String pin) async {
    if (!rules.isValidPin(pin)) throw const ValidationException('invalid_pin');
  }

  @override
  Future<void> saveStop(Stop stop) async {
    final i = _stops.indexWhere((s) => s.id == stop.id);
    if (i < 0) {
      _stops.add(Stop(_newId('s'), stop.nameUr, stop.nameEn, stop.position));
    } else {
      _stops[i] = stop;
    }
  }

  @override
  Future<void> setServiceEnabled(String code, bool enabled) async {
    final i = _services.indexWhere((s) => s.code == code);
    final s = _services[i];
    _services[i] = ServiceType(s.code, s.nameUr, s.nameEn, enabled: enabled);
  }

  @override
  Future<List<Complaint>> complaints() async => [..._complaints];

  @override
  Future<void> resolveComplaint(String id) async {
    final i = _complaints.indexWhere((c) => c.id == id);
    final c = _complaints[i];
    _complaints[i] = Complaint(
      id: c.id,
      driverId: c.driverId,
      phone: c.phone,
      message: c.message,
      createdAt: c.createdAt,
      resolved: true,
    );
  }
}
