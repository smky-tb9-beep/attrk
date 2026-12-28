import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

typedef PastCall = ({Driver driver, ServiceType service, DateTime at});

/// Drivers this customer called. Kept only on the phone.
abstract final class CallHistory {
  static const _key = 'call_history';
  static const _limit = 20;

  static Future<void> add(Driver driver, ServiceType service) async {
    try {
      final calls = [
        (driver: driver.publicView(), service: service, at: DateTime.now()),
        for (final c in await load())
          if (c.driver.id != driver.id || c.service.code != service.code) c,
      ];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode([
          for (final c in calls.take(_limit))
            {
              'driver': c.driver.toJson(),
              'service': c.service.toJson(),
              'at': c.at.toIso8601String(),
            },
        ]),
      );
    } catch (_) {
      // The call matters more than the record of it.
    }
  }

  /// Newest first.
  static Future<List<PastCall>> load() async {
    final text = (await SharedPreferences.getInstance()).getString(_key);
    if (text == null) return [];
    try {
      return [
        for (final j in jsonDecode(text) as List)
          (
            driver: Driver.fromJson(j['driver']),
            service: ServiceType.fromJson(j['service']),
            at: DateTime.parse(j['at']),
          ),
      ];
    } catch (_) {
      return []; // Saved by an older version, or damaged.
    }
  }
}
