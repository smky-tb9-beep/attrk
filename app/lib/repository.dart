import 'models.dart';

/// Codes: consent_required, invalid_phone, invalid_pin, position_required.
class ValidationException implements Exception {
  const ValidationException(this.code);
  final String code;

  @override
  String toString() => 'ValidationException($code)';
}

/// The only layer between the screens and the data.
abstract interface class Repository {
  bool get isDemo;

  // Customer
  Future<List<ServiceType>> services({bool includeDisabled = false});
  Future<List<Stop>> stops();

  /// `lastSeen` must be on the phone's clock: the server sends an age, not a
  /// time, so a phone with the wrong time still shows live drivers.
  Future<List<Driver>> listDrivers();
  Future<String> logCall(String driverId, String serviceCode);

  /// [phone] is needed only with a [rating].
  Future<void> submitFeedback(
    String callId, {
    required bool gotRide,
    int? rating,
    String? comment,
    String? phone,
  });
  Future<void> reportDriver(
    String driverId, {
    required String message,
    required String phone,
  });

  // Driver
  Future<Driver> ownListing();
  Future<void> setAvailability(bool available, GeoPoint? position);

  // Admin. An empty id means a new record.
  Future<List<Driver>> allDrivers();
  Future<void> saveDriver(Driver driver);
  Future<void> setDriverPin(String driverId, String pin);
  Future<void> saveStop(Stop stop);
  Future<void> setServiceEnabled(String code, bool enabled);
  Future<List<Complaint>> complaints();
  Future<void> resolveComplaint(String id);
}
