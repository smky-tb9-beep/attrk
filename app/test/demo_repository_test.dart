import 'package:esan_ride/demo_repository.dart';
import 'package:esan_ride/models.dart';
import 'package:esan_ride/repository.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher throwsCode(String code) =>
    throwsA(isA<ValidationException>().having((e) => e.code, 'code', code));

Driver newDriver({
  String phone = '0300 1112223',
  DriverStatus status = DriverStatus.pending,
  DateTime? consent,
}) => Driver(
  id: '',
  stopId: 's1',
  name: 'New',
  phone: phone,
  plate: 'DEMO-99',
  startMinutes: 0,
  endMinutes: 60,
  status: status,
  consentDate: consent,
  services: const [
    DriverService(rickshaw, {'seats': 3}),
  ],
);

void main() {
  late DateTime now;
  late DemoRepository repo;
  setUp(() {
    now = DateTime(2026, 12, 28, 12);
    repo = DemoRepository(clock: () => now);
  });

  test(
    'listDrivers returns only approved drivers in enabled services',
    () async {
      final all = await repo.allDrivers();
      expect(all.any((d) => d.status != DriverStatus.approved), isTrue);
      expect(
        (await repo.listDrivers()).every(
          (d) => d.status == DriverStatus.approved,
        ),
        isTrue,
      );
      await repo.setServiceEnabled(shifting, false);
      final listed = await repo.listDrivers();
      expect(listed, isNotEmpty);
      expect(listed.any((d) => d.service(shifting) != null), isFalse);
    },
  );

  test(
    'listDrivers hides consentDate, and live data of offline drivers',
    () async {
      final listed = await repo.listDrivers();
      expect(listed.any((d) => d.isLive), isTrue);
      expect(listed.any((d) => !d.isLive), isTrue);
      for (final d in listed) {
        expect(d.consentDate, isNull);
        expect(d.livePosition != null, d.isLive);
        expect(d.lastSeen != null, d.isLive);
      }
    },
  );

  test('driver stops being live after 5 minutes', () async {
    final id = (await repo.ownListing()).id;
    Future<bool> live() async =>
        (await repo.listDrivers()).firstWhere((d) => d.id == id).isLive;
    expect(await live(), isFalse);
    await repo.setAvailability(true, const GeoPoint(33.77, 72.36));
    expect(await live(), isTrue);
    now = now.add(const Duration(minutes: 5, seconds: 1));
    expect(await live(), isFalse);
    await repo.setAvailability(true, const GeoPoint(33.77, 72.36));
    await repo.setAvailability(false, null);
    expect(await live(), isFalse);
  });

  test('approving without consentDate throws consent_required', () async {
    await expectLater(
      repo.saveDriver(newDriver(status: DriverStatus.approved)),
      throwsCode('consent_required'),
    );
    await repo.saveDriver(
      newDriver(status: DriverStatus.approved, consent: now),
    );
    expect((await repo.listDrivers()).any((d) => d.name == 'New'), isTrue);
  });

  test('saveDriver normalizes the phone and rejects a bad one', () async {
    await expectLater(
      repo.saveDriver(newDriver(phone: '123')),
      throwsCode('invalid_phone'),
    );
    await repo.saveDriver(newDriver(phone: '+92 300 1112223'));
    final saved = (await repo.allDrivers()).firstWhere((d) => d.name == 'New');
    expect(saved.phone, '03001112223');
    expect(saved.id, isNotEmpty);
  });

  test('saveDriver with an existing id replaces that driver', () async {
    final before = await repo.allDrivers();
    await repo.saveDriver(before.first.copyWith(status: DriverStatus.hidden));
    final after = await repo.allDrivers();
    expect(after.length, before.length);
    expect(
      after.firstWhere((d) => d.id == before.first.id).status,
      DriverStatus.hidden,
    );
  });

  test('rating needs a valid phone; gotRide alone does not', () async {
    final id = (await repo.listDrivers()).first.id;
    final call = await repo.logCall(id, rickshaw);
    await repo.submitFeedback(call, gotRide: true);
    await expectLater(
      repo.submitFeedback(call, gotRide: true, rating: 5),
      throwsCode('invalid_phone'),
    );
    await repo.submitFeedback(
      call,
      gotRide: true,
      rating: 1,
      phone: '03001234567',
    );
    await repo.submitFeedback('unknown', gotRide: false);
  });

  test('a rating changes the driver average', () async {
    final before = (await repo.listDrivers()).firstWhere(
      (d) => d.rating != null,
    );
    final call = await repo.logCall(before.id, before.services.first.code);
    await repo.submitFeedback(
      call,
      gotRide: true,
      rating: 1,
      phone: '03001234567',
    );
    final after = (await repo.listDrivers()).firstWhere(
      (d) => d.id == before.id,
    );
    expect(after.rating, lessThan(before.rating!));
  });

  test('going available without a position throws position_required', () {
    expect(repo.setAvailability(true, null), throwsCode('position_required'));
  });

  test('a short PIN throws invalid_pin', () async {
    final id = (await repo.ownListing()).id;
    await expectLater(
      repo.setDriverPin(id, '12345'),
      throwsCode('invalid_pin'),
    );
    await repo.setDriverPin(id, '123456');
  });

  test('disabling a service hides it except from includeDisabled', () async {
    await repo.setServiceEnabled(loader, false);
    expect((await repo.services()).map((s) => s.code), [
      rickshaw,
      bike,
      shifting,
      car,
      bolan,
    ]);
    final all = await repo.services(includeDisabled: true);
    expect(all.firstWhere((s) => s.code == loader).enabled, isFalse);
  });

  test('a report appears in complaints and can be resolved', () async {
    final id = (await repo.listDrivers()).first.id;
    await expectLater(
      repo.reportDriver(id, message: 'Late', phone: 'x'),
      throwsCode('invalid_phone'),
    );
    await repo.reportDriver(id, message: 'Late', phone: '0300-1234567');
    final c = (await repo.complaints()).firstWhere((c) => c.message == 'Late');
    expect(c.phone, '03001234567');
    expect(c.resolved, isFalse);
    await repo.resolveComplaint(c.id);
    expect(
      (await repo.complaints()).firstWhere((x) => x.id == c.id).resolved,
      isTrue,
    );
  });

  test('saveStop adds, then edits', () async {
    final n = (await repo.stops()).length;
    await repo.saveStop(const Stop('', 'نیا', 'New', GeoPoint(33.7, 72.3)));
    final added = (await repo.stops()).last;
    expect(added.id, isNotEmpty);
    await repo.saveStop(Stop(added.id, 'نیا', 'Newer', added.position));
    expect((await repo.stops()).length, n + 1);
    expect((await repo.stops()).last.nameEn, 'Newer');
  });

  test('demo data matches the planned size and is clearly fake', () async {
    final listed = await repo.listDrivers();
    int count(String c) => listed.where((d) => d.service(c) != null).length;
    expect((await repo.stops()).length, 5);
    expect(listed.length, 28);
    expect(count(rickshaw), greaterThanOrEqualTo(10));
    expect(count(bike), 4);
    expect(count(car), 3);
    expect(count(bolan), 3);
    expect(count(loader), greaterThanOrEqualTo(5));
    expect(count(shifting), greaterThanOrEqualTo(3));
    expect(listed.any((d) => d.services.length > 1), isTrue);
    expect(listed.every((d) => d.plate.startsWith('DEMO-')), isTrue);
  });
}
