import 'package:esan_ride/demo_repository.dart';
import 'package:esan_ride/list_cache.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('cached drivers load with isLive false and livePosition null', () async {
    final repo = DemoRepository();
    final drivers = await repo.listDrivers();
    expect(drivers.any((d) => d.isLive), isTrue);
    await ListCache.save(drivers, await repo.stops());
    final cached = (await ListCache.load())!;
    expect(cached.drivers.length, drivers.length);
    expect(cached.stops.length, 5);
    expect(cached.drivers.any((d) => d.isLive), isFalse);
    expect(cached.drivers.every((d) => d.livePosition == null), isTrue);
    expect(DateTime.now().difference(cached.savedAt).inMinutes, 0);
  });

  test('missing cache returns null', () async {
    expect(await ListCache.load(), isNull);
  });

  test('corrupt cache returns null', () async {
    for (final bad in ['{not json', '[]', '{"drivers":[{}]}']) {
      SharedPreferences.setMockInitialValues({'driver_list': bad});
      expect(await ListCache.load(), isNull, reason: bad);
    }
  });
}
