import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

typedef CachedList = ({
  List<Driver> drivers,
  List<Stop> stops,
  DateTime savedAt,
});

/// The last driver list, kept on the phone so calls work without internet.
abstract final class ListCache {
  static const _key = 'driver_list';

  static Future<void> save(List<Driver> drivers, List<Stop> stops) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({
        'savedAt': DateTime.now().toIso8601String(),
        // publicView drops live data: an old list must never look live.
        'drivers': [for (final d in drivers) d.publicView().toJson()],
        'stops': [for (final s in stops) s.toJson()],
      }),
    );
  }

  /// Null when nothing usable is saved.
  static Future<CachedList?> load() async {
    final text = (await SharedPreferences.getInstance()).getString(_key);
    if (text == null) return null;
    try {
      final j = jsonDecode(text) as Map<String, dynamic>;
      return (
        drivers: [for (final d in j['drivers']) Driver.fromJson(d)],
        stops: [for (final s in j['stops']) Stop.fromJson(s)],
        savedAt: DateTime.parse(j['savedAt']),
      );
    } catch (_) {
      return null; // Saved by an older version, or damaged.
    }
  }
}
