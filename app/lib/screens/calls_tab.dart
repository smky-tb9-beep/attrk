import 'package:material_ui/material_ui.dart';

import '../call_history.dart';
import '../labels.dart';
import '../list_cache.dart';
import '../models.dart';
import '../repository.dart';
import 'driver_details_screen.dart';
import 'form_bits.dart';

class CallsTab extends StatefulWidget {
  const CallsTab({super.key, required this.repository});
  final Repository repository;

  @override
  State<CallsTab> createState() => _CallsTabState();
}

class _CallsTabState extends State<CallsTab> {
  List<PastCall>? _calls;
  Map<String, Stop> _stops = {};

  /// Drivers listed today. Null when offline, so saved details are used.
  Map<String, Driver>? _listed;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final calls = await CallHistory.load();
    Map<String, Driver>? listed;
    var stops = <Stop>[];
    try {
      listed = {for (final d in await widget.repository.listDrivers()) d.id: d};
      stops = await widget.repository.stops();
    } catch (_) {
      stops = (await ListCache.load())?.stops ?? [];
    }
    if (!mounted) return;
    setState(() {
      _calls = calls;
      _listed = listed;
      _stops = {for (final s in stops) s.id: s};
    });
  }

  Future<void> _open(Driver driver, ServiceType service) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DriverDetailsScreen(
          repository: widget.repository,
          driver: driver,
          service: service,
          stops: _stops,
        ),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final calls = _calls;
    if (calls == null) return const Center(child: CircularProgressIndicator());
    if (calls.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(context.l10n.noCalls, textAlign: TextAlign.center),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [for (final c in calls) _row(context, c)],
    );
  }

  Widget _row(BuildContext context, PastCall c) {
    final listed = _listed;
    final now = listed == null ? c.driver : listed[c.driver.id];
    // The driver may have stopped offering this service.
    final driver = now?.service(c.service.code) == null ? null : now;
    final date = MaterialLocalizations.of(context).formatShortMonthDay(c.at);
    final time = context.time(c.at.hour * 60 + c.at.minute);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: DriverAvatar(
          path: c.driver.photoPath,
          live: driver?.isLive ?? false,
        ),
        title: Text(c.driver.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.joinFacts([context.serviceName(c.service), date, time]),
            ),
            if (driver == null) Text(context.l10n.noLongerListed),
          ],
        ),
        trailing: driver == null ? null : const Icon(Icons.call),
        onTap: driver == null ? null : () => _open(driver, c.service),
      ),
    );
  }
}
