import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../labels.dart';
import '../models.dart';
import '../repository.dart';
import 'driver_details_screen.dart';
import 'load_error.dart';

class DriverScreen extends StatefulWidget {
  const DriverScreen({super.key, required this.repository});
  final Repository repository;

  @override
  State<DriverScreen> createState() => _DriverScreenState();
}

class _DriverScreenState extends State<DriverScreen> {
  Driver? _driver;
  Map<String, Stop> _stops = {};
  bool _loadFailed = false;
  bool _available = false;
  bool _updateFailed = false;
  bool _sending = false;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _load();
    // "Still here": keeps a parked driver live.
    _timer = Timer.periodic(const Duration(minutes: 2), (_) {
      if (_available) _send(true);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final driver = await widget.repository.ownListing();
      final stops = await widget.repository.stops();
      if (!mounted) return;
      setState(() {
        _loadFailed = false;
        _driver = driver;
        _available = driver.isLive;
        _stops = {for (final s in stops) s.id: s};
      });
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  Future<void> _send(bool available) async {
    if (_sending) return;
    setState(() => _sending = true);
    var failed = false;
    try {
      // shortcut: the stop stands in for GPS, replace with live sharing in phase 2.
      await widget.repository.setAvailability(
        available,
        available ? _stops[_driver!.stopId]?.position : null,
      );
    } catch (_) {
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      _updateFailed = failed;
      if (!failed) _available = available;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.driverMode)),
      body: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    if (_loadFailed) return LoadError(onRetry: _load);
    final driver = _driver;
    if (driver == null) return const Center(child: CircularProgressIndicator());
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: _available
              ? colors.primaryContainer
              : colors.surfaceContainerHighest,
          child: SwitchListTile(
            contentPadding: const EdgeInsets.all(20),
            value: _available,
            onChanged: _sending ? null : _send,
            title: Text(
              _available ? l10n.available : l10n.busy,
              style: theme.textTheme.headlineMedium,
            ),
            subtitle: _updateFailed
                ? null
                : Text(
                    driver.status != DriverStatus.approved
                        ? l10n.notApproved
                        : _available
                        ? l10n.visibleNow
                        : l10n.notLive,
                  ),
          ),
        ),
        if (_updateFailed)
          Card(
            color: colors.errorContainer,
            child: ListTile(
              leading: const Icon(Icons.cloud_off),
              title: Text(l10n.notVisible),
            ),
          ),
        if (widget.repository.isDemo)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(l10n.demoLocation),
          ),
        const SizedBox(height: 16),
        Text(l10n.myListing, style: theme.textTheme.titleLarge),
        ListTile(
          leading: const Icon(Icons.person),
          title: Text(driver.name),
          subtitle: Text(driver.phone),
        ),
        // The switch above already shows live status.
        DriverListing(driver: driver.publicView(), stops: _stops),
        const SizedBox(height: 8),
        Text(l10n.askAdmin),
      ],
    );
  }
}
