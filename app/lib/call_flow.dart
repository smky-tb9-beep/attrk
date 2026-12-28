import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'models.dart';
import 'repository.dart';

enum CallResult { demoMessage, dialerOpened, showNumber }

class PendingFollowUp {
  const PendingFollowUp({
    required this.callId,
    required this.driverName,
    required this.serviceCode,
    required this.tappedAt,
  });
  final String callId, driverName, serviceCode;
  final DateTime tappedAt;
}

class CallFlow {
  CallFlow(
    this._repository, {
    Future<bool> Function(Uri)? launch,
    DateTime Function()? clock,
  }) : _launch = launch ?? launchUrl,
       _now = clock ?? DateTime.now;

  static const _key = 'follow_up';

  final Repository _repository;
  final Future<bool> Function(Uri) _launch;
  final DateTime Function() _now;

  Future<CallResult>? _lastCall;
  DateTime? _lastTap;
  Future<void>? _logging;

  /// A second tap within 3 seconds counts as the same call.
  Future<CallResult> call(Driver driver, String serviceCode) {
    final now = _now();
    if (_lastTap case final last?
        when now.difference(last) < const Duration(seconds: 3)) {
      return _lastCall!;
    }
    _lastTap = now;
    // Not awaited: slow internet must never delay the dialer.
    _logging = _log(driver, serviceCode, now);
    return _lastCall = _dial(driver.phone);
  }

  Future<CallResult> _dial(String phone) async {
    if (_repository.isDemo) return CallResult.demoMessage;
    try {
      final opened = await _launch(Uri(scheme: 'tel', path: phone));
      return opened ? CallResult.dialerOpened : CallResult.showNumber;
    } catch (_) {
      return CallResult.showNumber;
    }
  }

  /// Only the latest call is asked about.
  Future<void> _log(Driver driver, String serviceCode, DateTime at) async {
    try {
      final callId = await _repository.logCall(driver.id, serviceCode);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode({
          'callId': callId,
          'driverName': driver.name,
          'serviceCode': serviceCode,
          'tappedAt': at.toIso8601String(),
        }),
      );
    } catch (_) {
      // The call matters more than the record of it.
    }
  }

  /// The call to ask about, once. Null when none is due.
  Future<PendingFollowUp?> takeDueFollowUp() async {
    await _logging;
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_key);
    if (text == null) return null;
    try {
      final j = jsonDecode(text) as Map<String, dynamic>;
      final tappedAt = DateTime.parse(j['tappedAt']);
      // Shorter in the demo, so it can be shown in a meeting.
      final delay = Duration(minutes: _repository.isDemo ? 1 : 30);
      if (_now().difference(tappedAt) < delay) return null;
      await prefs.remove(_key);
      return PendingFollowUp(
        callId: j['callId'],
        driverName: j['driverName'],
        serviceCode: j['serviceCode'],
        tappedAt: tappedAt,
      );
    } catch (_) {
      await prefs.remove(_key);
      return null;
    }
  }
}
