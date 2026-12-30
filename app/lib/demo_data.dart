import 'models.dart';

// Everything here is made up. Stop positions are approximate.

const demoServices = [
  ServiceType(rickshaw, 'رکشہ', 'Rickshaw'),
  ServiceType(bike, 'بائیک', 'Bike'),
  ServiceType(loader, 'لوڈر رکشہ', 'Loader rickshaw'),
  ServiceType(shifting, 'گھر کی شفٹنگ', 'Home shifting'),
  ServiceType(car, 'کار', 'Cars'),
  ServiceType(bolan, 'سوزوکی بولان (کیری ڈبہ)', 'Suzuki Bolan (Carry Daba)'),
];

const demoStops = [
  Stop('s1', 'فوارہ چوک', 'Fawara Chowk', GeoPoint(33.7667, 72.3609)),
  Stop('s2', 'ریلوے اسٹیشن', 'Railway Station', GeoPoint(33.7722, 72.3650)),
  Stop('s3', 'لاری اڈہ', 'Bus Stand', GeoPoint(33.7610, 72.3570)),
  Stop('s4', 'سول بازار', 'Civil Bazaar', GeoPoint(33.7690, 72.3580)),
  Stop('s5', 'ڈسٹرکٹ ہسپتال', 'District Hospital', GeoPoint(33.7745, 72.3540)),
];

/// The driver shown on the driver screen. Starts Busy.
const demoOwnDriverId = 'd1';

/// Drivers who are live when the demo starts.
const demoLiveIds = {
  'd2', 'd3', 'd5', 'd7', 'd9', 'd11', 'd13', 'd16', 'd17', //
  'd20', 'd22', 'd24', 'd25', 'd27',
};

const _seats3 = DriverService(rickshaw, {'seats': 3});
const _seats6 = DriverService(rickshaw, {'seats': 6});

const _car4 = DriverService(car, {'seats': 4});
const _bolan7 = DriverService(bolan, {'seats': 7});

const _bikeHelmet = DriverService(bike, {'helmet': true});
const _bike = DriverService(bike, {'helmet': false});

DriverService _load(int kg, {bool covered = false, bool helper = false}) =>
    DriverService(loader, {
      'capacityKg': kg,
      'covered': covered,
      'helper': helper,
    });

DriverService _shift(String type, String size, int helpers, bool packing) =>
    DriverService(shifting, {
      'vehicleType': type,
      'size': size,
      'helpers': helpers,
      'packing': packing,
      'areas': 'اٹک، حضرو، کامرہ',
    });

List<Driver> demoDrivers() {
  Driver d(
    int n,
    String name,
    String stop,
    List<DriverService> services, {
    double? rating,
    DriverStatus status = DriverStatus.approved,
  }) => Driver(
    id: 'd$n',
    stopId: stop,
    name: name,
    phone: '0300${n.toString().padLeft(7, '0')}',
    plate: 'DEMO-${n.toString().padLeft(3, '0')}',
    startMinutes: 8 * 60,
    endMinutes: (n.isEven ? 20 : 22) * 60,
    status: status,
    consentDate: status == DriverStatus.approved ? DateTime(2026, 12) : null,
    services: services,
    rating: rating,
    // A sample picture. Other services fall back to their drawing.
    vehiclePhotoPath: services.first.code == rickshaw
        ? 'assets/demo/rickshaw.jpg'
        : null,
  );

  return [
    d(1, 'محمد اسلم', 's1', const [_seats3], rating: 4.6),
    d(2, 'علی رضا', 's1', const [_seats3], rating: 4.8),
    d(3, 'عمران خان', 's2', const [_seats6], rating: 4.2),
    d(4, 'شاہد محمود', 's2', const [_seats3]),
    d(5, 'ندیم اختر', 's3', const [_seats6], rating: 3.9),
    d(6, 'ساجد حسین', 's3', const [_seats3], rating: 4.4),
    d(7, 'طارق محمود', 's4', const [_seats3], rating: 4.7),
    d(8, 'بلال احمد', 's4', const [_seats3]),
    d(9, 'فیصل ملک', 's5', const [_seats6], rating: 4.1),
    d(10, 'رفیق احمد', 's5', const [_seats3], rating: 4.0),
    d(11, 'جاوید اقبال', 's1', [_load(500)], rating: 4.5),
    d(12, 'اکرم خان', 's2', [_load(800, covered: true)]),
    d(13, 'یاسر علی', 's3', [_load(700, helper: true)], rating: 4.3),
    d(14, 'کاشف محمود', 's3', [_load(1000, covered: true, helper: true)]),
    // Offers two services.
    d(15, 'وقاص احمد', 's4', [_load(600), _seats3], rating: 4.9),
    d(16, 'حاجی نواز', 's3', [
      _shift('shehzore', '12 ft', 3, true),
    ], rating: 4.7),
    d(17, 'زاہد خان', 's4', [_shift('pickup', '8 ft', 2, false)], rating: 4.2),
    d(18, 'سلیم اختر', 's2', [_shift('truck', '18 ft', 4, true)]),
    d(19, 'نوید انجم', 's5', const [_seats3], status: DriverStatus.pending),
    d(20, 'حمزہ علی', 's1', const [_bikeHelmet], rating: 4.6),
    d(21, 'عثمان غنی', 's2', const [_bike], rating: 4.3),
    d(22, 'ارسلان خان', 's4', const [_bikeHelmet]),
    d(23, 'سفیان احمد', 's3', const [_bike], rating: 4.5),
    d(24, 'کامران شاہ', 's1', const [_car4], rating: 4.7),
    d(25, 'عدنان خان', 's5', const [_car4], rating: 4.4),
    d(26, 'فرحان علی', 's2', const [_car4]),
    d(27, 'اشفاق احمد', 's3', const [_bolan7], rating: 4.5),
    d(28, 'منیر حسین', 's4', const [_bolan7], rating: 4.2),
    d(29, 'گل زمان', 's2', const [_bolan7]),
  ];
}
