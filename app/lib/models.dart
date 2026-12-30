class GeoPoint {
  const GeoPoint(this.lat, this.lng);
  final double lat, lng;

  Map<String, dynamic> toJson() => {'lat': lat, 'lng': lng};
  factory GeoPoint.fromJson(Map<String, dynamic> j) =>
      GeoPoint((j['lat'] as num).toDouble(), (j['lng'] as num).toDouble());
}

/// Known service codes. The list itself is data, so more can be added later.
const rickshaw = 'rickshaw',
    bike = 'bike',
    loader = 'loader',
    shifting = 'shifting',
    car = 'car',
    bolan = 'bolan';
const vehicleTypes = ['pickup', 'shehzore', 'truck'];

class ServiceType {
  const ServiceType(this.code, this.nameUr, this.nameEn, {this.enabled = true});
  final String code, nameUr, nameEn;
  final bool enabled;

  Map<String, dynamic> toJson() => {
    'code': code,
    'nameUr': nameUr,
    'nameEn': nameEn,
    'enabled': enabled,
  };
  factory ServiceType.fromJson(Map<String, dynamic> j) =>
      ServiceType(j['code'], j['nameUr'], j['nameEn'], enabled: j['enabled']);
}

class Stop {
  const Stop(this.id, this.nameUr, this.nameEn, this.position);
  final String id, nameUr, nameEn;
  final GeoPoint position;

  Map<String, dynamic> toJson() => {
    'id': id,
    'nameUr': nameUr,
    'nameEn': nameEn,
    'position': position.toJson(),
  };
  factory Stop.fromJson(Map<String, dynamic> j) =>
      Stop(j['id'], j['nameUr'], j['nameEn'], GeoPoint.fromJson(j['position']));
}

/// Detail keys: `seats`; `helmet`; `capacityKg`, `covered`, `helper`;
/// `vehicleType`, `size`, `helpers`, `packing`, `areas`.
class DriverService {
  const DriverService(this.code, this.details);
  final String code;
  final Map<String, dynamic> details;

  Map<String, dynamic> toJson() => {'code': code, 'details': details};
  factory DriverService.fromJson(Map<String, dynamic> j) =>
      DriverService(j['code'], Map<String, dynamic>.from(j['details']));
}

enum DriverStatus { pending, approved, hidden }

class Driver {
  const Driver({
    required this.id,
    required this.stopId,
    required this.name,
    required this.phone,
    required this.plate,
    required this.startMinutes,
    required this.endMinutes,
    required this.status,
    required this.services,
    this.photoPath,
    this.vehiclePhotoPath,
    this.consentDate,
    this.rating,
    this.ratingCount = 0,
    this.isLive = false,
    this.livePosition,
    this.lastSeen,
  });

  final String id, stopId, name, phone, plate;
  final String? photoPath, vehiclePhotoPath;

  /// Minutes after midnight.
  final int startMinutes, endMinutes;
  final DriverStatus status;
  final DateTime? consentDate, lastSeen;
  final List<DriverService> services;
  final double? rating;
  final int ratingCount;
  final bool isLive;
  final GeoPoint? livePosition;

  DriverService? service(String code) =>
      services.where((s) => s.code == code).firstOrNull;

  Driver copyWith({String? id, String? phone, DriverStatus? status}) => Driver(
    id: id ?? this.id,
    stopId: stopId,
    name: name,
    phone: phone ?? this.phone,
    plate: plate,
    photoPath: photoPath,
    vehiclePhotoPath: vehiclePhotoPath,
    startMinutes: startMinutes,
    endMinutes: endMinutes,
    status: status ?? this.status,
    consentDate: consentDate,
    services: services,
    rating: rating,
    ratingCount: ratingCount,
    isLive: isLive,
    livePosition: livePosition,
    lastSeen: lastSeen,
  );

  /// What a customer may see. Live data is absent unless passed in.
  Driver publicView({
    List<DriverService>? services,
    double? rating,
    int? ratingCount,
    GeoPoint? livePosition,
    DateTime? lastSeen,
  }) => Driver(
    id: id,
    stopId: stopId,
    name: name,
    phone: phone,
    plate: plate,
    photoPath: photoPath,
    vehiclePhotoPath: vehiclePhotoPath,
    startMinutes: startMinutes,
    endMinutes: endMinutes,
    status: status,
    services: services ?? this.services,
    rating: rating ?? this.rating,
    ratingCount: ratingCount ?? this.ratingCount,
    isLive: livePosition != null,
    livePosition: livePosition,
    lastSeen: lastSeen,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'stopId': stopId,
    'name': name,
    'phone': phone,
    'plate': plate,
    'photoPath': photoPath,
    'vehiclePhotoPath': vehiclePhotoPath,
    'startMinutes': startMinutes,
    'endMinutes': endMinutes,
    'status': status.name,
    'consentDate': consentDate?.toIso8601String(),
    'lastSeen': lastSeen?.toIso8601String(),
    'services': [for (final s in services) s.toJson()],
    'rating': rating,
    'ratingCount': ratingCount,
    'isLive': isLive,
    'livePosition': livePosition?.toJson(),
  };

  factory Driver.fromJson(Map<String, dynamic> j) => Driver(
    id: j['id'],
    stopId: j['stopId'],
    name: j['name'],
    phone: j['phone'],
    plate: j['plate'],
    photoPath: j['photoPath'],
    vehiclePhotoPath: j['vehiclePhotoPath'],
    startMinutes: j['startMinutes'],
    endMinutes: j['endMinutes'],
    status: DriverStatus.values.byName(j['status']),
    consentDate: _date(j['consentDate']),
    lastSeen: _date(j['lastSeen']),
    services: [for (final s in j['services']) DriverService.fromJson(s)],
    rating: (j['rating'] as num?)?.toDouble(),
    ratingCount: j['ratingCount'] ?? 0,
    isLive: j['isLive'],
    livePosition: j['livePosition'] == null
        ? null
        : GeoPoint.fromJson(j['livePosition']),
  );
}

DateTime? _date(dynamic s) => s == null ? null : DateTime.parse(s as String);

class Complaint {
  const Complaint({
    required this.id,
    required this.driverId,
    required this.phone,
    required this.message,
    required this.createdAt,
    this.resolved = false,
  });
  final String id, driverId, phone, message;
  final DateTime createdAt;
  final bool resolved;
}
