import 'package:esan_ride/call_flow.dart';
import 'package:esan_ride/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// Behaves like the real app: calls dial.
class LiveRepository extends FlakyRepository {
  int calls = 0;

  @override
  bool get isDemo => false;

  @override
  Future<String> logCall(String driverId, String serviceCode) {
    calls++;
    return super.logCall(driverId, serviceCode);
  }
}

void main() {
  late LiveRepository repo;
  late Driver driver;
  late DateTime now;
  late List<Uri> launched;
  var launchWorks = true;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repo = LiveRepository();
    driver = (await repo.listDrivers()).first;
    now = DateTime(2026, 12, 28, 12);
    launched = [];
    launchWorks = true;
  });

  Future<bool> launch(Uri uri) async {
    launched.add(uri);
    return launchWorks;
  }

  CallFlow flow([FlakyRepository? r]) =>
      CallFlow(r ?? repo, launch: launch, clock: () => now);

  test('demo call never launches the dialer', () async {
    final f = flow(FlakyRepository());
    expect(await f.call(driver, rickshaw), CallResult.demoMessage);
    expect(launched, isEmpty);
  });

  test('non-demo call launches tel: with the phone number', () async {
    expect(await flow().call(driver, rickshaw), CallResult.dialerOpened);
    expect(launched.single.toString(), 'tel:${driver.phone}');
  });

  test('dialer opens even when logCall throws', () async {
    repo.offline = true;
    final f = flow();
    expect(await f.call(driver, rickshaw), CallResult.dialerOpened);
    now = now.add(const Duration(hours: 1));
    expect(await f.takeDueFollowUp(), isNull);
  });

  test('failed or throwing launch returns showNumber', () async {
    launchWorks = false;
    expect(await flow().call(driver, rickshaw), CallResult.showNumber);
    final f = CallFlow(repo, launch: (_) => throw Exception('no dialer'));
    expect(await f.call(driver, rickshaw), CallResult.showNumber);
  });

  test('two quick taps log one call; a later one logs again', () async {
    final f = flow();
    await f.call(driver, rickshaw);
    await f.call(driver, rickshaw);
    expect(repo.calls, 1);
    expect(launched.length, 1);
    now = now.add(const Duration(seconds: 10));
    await f.call(driver, rickshaw);
    expect(repo.calls, 2);
  });

  test('follow-up is due after 30 minutes, and only once', () async {
    final f = flow();
    await f.call(driver, shifting);
    now = now.add(const Duration(minutes: 29));
    expect(await f.takeDueFollowUp(), isNull);
    now = now.add(const Duration(minutes: 1));
    // A new instance, as after an app restart.
    final due = (await flow().takeDueFollowUp())!;
    expect(due.driverName, driver.name);
    expect(due.serviceCode, shifting);
    expect(await f.takeDueFollowUp(), isNull);
  });

  test('demo follow-up is due after 1 minute', () async {
    final f = flow(FlakyRepository());
    await f.call(driver, rickshaw);
    now = now.add(const Duration(seconds: 59));
    expect(await f.takeDueFollowUp(), isNull);
    now = now.add(const Duration(seconds: 1));
    expect(await f.takeDueFollowUp(), isNotNull);
  });

  test('damaged saved follow-up is ignored', () async {
    SharedPreferences.setMockInitialValues({'follow_up': '{bad'});
    expect(await flow().takeDueFollowUp(), isNull);
  });
}
