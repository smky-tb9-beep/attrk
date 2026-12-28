import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../driver_rules.dart';
import '../labels.dart';
import '../list_cache.dart';
import '../location.dart';
import '../models.dart';
import '../repository.dart';
import 'driver_details_screen.dart';
import 'driver_map.dart';
import 'load_error.dart';

class DriverListScreen extends StatefulWidget {
  const DriverListScreen({
    super.key,
    required this.repository,
    required this.service,
    this.locate = currentPosition,
    this.mapsEnabled = const String.fromEnvironment('MAPS_API_KEY') != '',
  });
  final Repository repository;
  final ServiceType service;
  final Future<GeoPoint?> Function() locate;
  final bool mapsEnabled;

  @override
  State<DriverListScreen> createState() => _DriverListScreenState();
}

class _DriverListScreenState extends State<DriverListScreen> {
  List<Driver>? _drivers;
  Map<String, Stop> _stops = {};
  DateTime? _savedAt; // Set when showing the saved list.
  bool _failed = false;

  bool _locating = true;
  bool _locationFailed = false;
  GeoPoint? _from;
  Stop? _chosenStop;

  DriverFilter _filter = const DriverFilter();
  bool _showMap = false;
  late final Timer _timer;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _locate();
    _load();
    _lifecycle = AppLifecycleListener(onResume: _load);
    _timer = Timer.periodic(const Duration(seconds: 60), (_) {
      final state = WidgetsBinding.instance.lifecycleState;
      final inFront = state == null || state == AppLifecycleState.resumed;
      if (inFront && ModalRoute.of(context)!.isCurrent) _load();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    GeoPoint? at;
    try {
      at = await widget.locate();
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _locating = false;
      _locationFailed = at == null;
      _from = at;
    });
  }

  Future<void> _load() async {
    try {
      final drivers = await widget.repository.listDrivers();
      final stops = await widget.repository.stops();
      if (!mounted) return;
      setState(() {
        _show(drivers, stops);
        _savedAt = null;
      });
      await ListCache.save(drivers, stops);
    } catch (_) {
      final cached = await ListCache.load();
      if (!mounted) return;
      setState(() {
        if (cached == null) {
          _failed = true;
          _drivers = null;
        } else {
          _show(cached.drivers, cached.stops);
          _savedAt = cached.savedAt;
        }
      });
    }
  }

  void _show(List<Driver> drivers, List<Stop> stops) {
    _failed = false;
    _drivers = drivers;
    _stops = {for (final s in stops) s.id: s};
  }

  void _chooseStop(Stop s) => setState(() {
    _chosenStop = s;
    _from = s.position;
  });

  Future<void> _openDriver(Driver d) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DriverDetailsScreen(
          repository: widget.repository,
          driver: d,
          serviceCode: widget.service.code,
          stops: _stops,
        ),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.serviceName(widget.service)),
        actions: [
          if (widget.mapsEnabled && _from != null)
            IconButton(
              tooltip: _showMap ? context.l10n.showList : context.l10n.showMap,
              onPressed: () => setState(() => _showMap = !_showMap),
              icon: Icon(_showMap ? Icons.list : Icons.map),
            ),
        ],
      ),
      body: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    if (_failed) return LoadError(onRetry: _load);
    final drivers = _drivers;
    if (_locating || drivers == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final from = _from;
    if (from == null) return _stopPicker(context);

    final code = widget.service.code;
    final now = DateTime.now();
    final shown = sortDrivers(
      [
        for (final d in drivers)
          if (d.service(code) case final s? when matchesFilter(s, _filter))
            asOf(d, now),
      ],
      _stops,
      from,
    );
    final filters = _Filters(
      code: code,
      filter: _filter,
      onChanged: (f) => setState(() => _filter = f),
    );
    if (_showMap) {
      return Column(
        children: [
          if (_savedAt case final at?) _savedNotice(context, at),
          filters,
          Expanded(
            child: DriverMap(
              drivers: shown,
              stops: _stops,
              center: from,
              onTap: _openDriver,
            ),
          ),
        ],
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (_savedAt case final at?) _savedNotice(context, at),
          _whereRow(context),
          filters,
          const SizedBox(height: 8),
          if (shown.isEmpty) ...[
            const SizedBox(height: 32),
            Text(context.l10n.noDrivers, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            if (_Filters.has(code))
              Center(
                child: FilledButton.tonal(
                  onPressed: () =>
                      setState(() => _filter = const DriverFilter()),
                  child: Text(context.l10n.clearFilters),
                ),
              ),
          ],
          for (final d in shown)
            DriverCard(
              driver: d,
              service: d.service(code)!,
              stops: _stops,
              meters: driverDistance(d, _stops, from),
              onTap: () => _openDriver(d),
            ),
        ],
      ),
    );
  }

  Widget _stopPicker(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      Text(
        _locationFailed ? context.l10n.locationOff : context.l10n.chooseStop,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 12),
      Card(
        child: ListTile(
          leading: const Icon(Icons.my_location),
          title: Text(context.l10n.nearYou),
          onTap: () {
            setState(() {
              _locating = true;
              _chosenStop = null;
            });
            _locate();
          },
        ),
      ),
      for (final s in _stops.values)
        Card(
          child: ListTile(
            leading: const Icon(Icons.place),
            title: Text(context.stopName(s)),
            onTap: () => _chooseStop(s),
          ),
        ),
    ],
  );

  Widget _whereRow(BuildContext context) => Row(
    children: [
      const Icon(Icons.place),
      const SizedBox(width: 8),
      Expanded(
        flex: 2,
        child: Text(
          _chosenStop == null
              ? context.l10n.nearYou
              : context.l10n.nearStop(context.stopName(_chosenStop)),
        ),
      ),
      Expanded(
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: () => setState(() {
              _from = null;
              _locationFailed = false;
            }),
            child: Text(context.l10n.change),
          ),
        ),
      ),
    ],
  );

  Widget _savedNotice(BuildContext context, DateTime at) {
    final date = MaterialLocalizations.of(context).formatShortDate(at);
    final time = TimeOfDay.fromDateTime(at).format(context);
    return Card(
      color: Theme.of(context).colorScheme.tertiaryContainer,
      child: ListTile(
        leading: const Icon(Icons.cloud_off),
        title: Text(context.l10n.savedList('$date, $time')),
      ),
    );
  }
}

class DriverCard extends StatelessWidget {
  const DriverCard({
    super.key,
    required this.driver,
    required this.service,
    required this.stops,
    required this.meters,
    required this.onTap,
  });
  final Driver driver;
  final DriverService service;
  final Map<String, Stop> stops;
  final double meters;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final live = driver.isLive;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(driver.name, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    live ? Icons.sensors : Icons.schedule,
                    size: 20,
                    color: live
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      context.availability(driver, stops),
                      style: live
                          ? TextStyle(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            )
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                context.joinFacts([
                  if (meters.isFinite)
                    context.l10n.distanceKm((meters / 1000).toStringAsFixed(1)),
                  ...context.serviceDetails(service),
                  if (driver.rating case final r?) '★ ${r.toStringAsFixed(1)}',
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({
    required this.code,
    required this.filter,
    required this.onChanged,
  });
  final String code;
  final DriverFilter filter;
  final ValueChanged<DriverFilter> onChanged;

  static bool has(String code) => code == loader || code == shifting;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final f = filter;

    // Tapping a chosen chip clears it.
    Widget chip<T>(
      String label,
      T value,
      T? current,
      DriverFilter Function(T?) make,
    ) => FilterChip(
      label: Text(label),
      selected: current == value,
      onSelected: (on) => onChanged(make(on ? value : null)),
    );

    DriverFilter load({int? kg, bool? covered, bool? helper}) =>
        DriverFilter(minCapacityKg: kg, covered: covered, helper: helper);
    DriverFilter shift({String? type, int? helpers, bool? packing}) =>
        DriverFilter(vehicleType: type, minHelpers: helpers, packing: packing);

    return Wrap(
      spacing: 8,
      children: [
        if (code == loader) ...[
          for (final kg in const [700, 1000])
            chip(
              l10n.capacityFrom('$kg'),
              kg,
              f.minCapacityKg,
              (v) => load(kg: v, covered: f.covered, helper: f.helper),
            ),
          for (final covered in const [true, false])
            chip(
              covered ? l10n.covered : l10n.openBody,
              covered,
              f.covered,
              (v) => load(kg: f.minCapacityKg, covered: v, helper: f.helper),
            ),
          chip(
            l10n.helper,
            true,
            f.helper,
            (v) => load(kg: f.minCapacityKg, covered: f.covered, helper: v),
          ),
        ],
        if (code == shifting) ...[
          for (final type in vehicleTypes)
            chip(
              context.vehicleName(type),
              type,
              f.vehicleType,
              (v) => shift(type: v, helpers: f.minHelpers, packing: f.packing),
            ),
          for (final n in const [3, 4])
            chip(
              l10n.helpersFrom('$n'),
              n,
              f.minHelpers,
              (v) => shift(type: f.vehicleType, helpers: v, packing: f.packing),
            ),
          chip(
            l10n.packing,
            true,
            f.packing,
            (v) =>
                shift(type: f.vehicleType, helpers: f.minHelpers, packing: v),
          ),
        ],
      ],
    );
  }
}
