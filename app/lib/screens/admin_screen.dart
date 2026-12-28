import 'package:material_ui/material_ui.dart';

import '../driver_rules.dart';
import '../labels.dart';
import '../location.dart';
import '../models.dart';
import '../repository.dart';
import 'driver_form_screen.dart';
import 'form_bits.dart';
import 'load_error.dart';
import 'report_sheet.dart';

typedef _AdminData = ({
  List<Driver> drivers,
  List<Stop> stops,
  List<ServiceType> services,
  List<Complaint> complaints,
});

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key, required this.repository});
  final Repository repository;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  _AdminData? _data;
  bool _failed = false;

  Repository get _repo => widget.repository;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = (
        drivers: await _repo.allDrivers(),
        stops: await _repo.stops(),
        services: await _repo.services(includeDisabled: true),
        complaints: await _repo.complaints(),
      );
      if (!mounted) return;
      setState(() {
        _failed = false;
        _data = data;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _change(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      if (mounted) showMessage(context, context.l10n.saveError);
    }
    if (mounted) await _load();
  }

  Future<void> _openDriver([Driver? d]) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DriverFormScreen(repository: _repo, driver: d),
      ),
    );
    if (mounted) await _load();
  }

  Future<void> _openStop([Stop? s]) async {
    await showFormSheet<void>(context, _StopSheet(repository: _repo, stop: s));
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = _data;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.adminMode),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: l10n.tabDrivers),
              Tab(text: l10n.tabStops),
              Tab(text: l10n.tabServices),
              Tab(text: l10n.tabComplaints),
            ],
          ),
        ),
        body: _failed
            ? LoadError(onRetry: _load)
            : data == null
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _drivers(context, data),
                  _stops(context, data),
                  _services(context, data),
                  _complaints(context, data),
                ],
              ),
      ),
    );
  }

  Widget _addButton(String label, VoidCallback onPressed) => Padding(
    padding: const EdgeInsets.all(16),
    child: FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add),
      label: Text(label),
    ),
  );

  Widget _drivers(BuildContext context, _AdminData data) {
    final stops = {for (final s in data.stops) s.id: s};
    return ListView(
      children: [
        _addButton(context.l10n.addDriver, _openDriver),
        for (final d in data.drivers)
          ListTile(
            leading: Icon(switch (d.status) {
              DriverStatus.pending => Icons.hourglass_empty,
              DriverStatus.approved => Icons.check_circle,
              DriverStatus.hidden => Icons.visibility_off,
            }),
            title: Text(d.name),
            subtitle: Text(
              '${statusName(context, d.status)} · '
              '${context.stopName(stops[d.stopId])}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openDriver(d),
          ),
      ],
    );
  }

  Widget _stops(BuildContext context, _AdminData data) => ListView(
    children: [
      _addButton(context.l10n.addStop, _openStop),
      for (final s in data.stops)
        ListTile(
          leading: const Icon(Icons.place),
          title: Text(context.stopName(s)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _openStop(s),
        ),
    ],
  );

  Widget _services(BuildContext context, _AdminData data) => ListView(
    children: [
      for (final s in data.services)
        SwitchListTile(
          title: Text(context.serviceName(s)),
          value: s.enabled,
          onChanged: (on) => _change(() => _repo.setServiceEnabled(s.code, on)),
        ),
    ],
  );

  Widget _complaints(BuildContext context, _AdminData data) {
    final l10n = context.l10n;
    final names = {for (final d in data.drivers) d.id: d.name};
    if (data.complaints.isEmpty) return Center(child: Text(l10n.noComplaints));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final c in data.complaints)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Text(
                    names[c.driverId] ?? c.driverId,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(c.message),
                  Text(
                    '${c.phone} · ${MaterialLocalizations.of(context).formatMediumDate(c.createdAt)}',
                  ),
                  if (c.resolved)
                    Text(l10n.resolved)
                  else
                    FilledButton.tonal(
                      onPressed: () =>
                          _change(() => _repo.resolveComplaint(c.id)),
                      child: Text(l10n.markResolved),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _StopSheet extends StatefulWidget {
  const _StopSheet({required this.repository, this.stop});
  final Repository repository;
  final Stop? stop;

  @override
  State<_StopSheet> createState() => _StopSheetState();
}

class _StopSheetState extends State<_StopSheet> {
  final _form = GlobalKey<FormState>();
  late final _urdu = TextEditingController(text: widget.stop?.nameUr);
  late final _english = TextEditingController(text: widget.stop?.nameEn);
  late final _lat = TextEditingController(
    text: widget.stop?.position.lat.toString(),
  );
  late final _lng = TextEditingController(
    text: widget.stop?.position.lng.toString(),
  );
  bool _busy = false;
  bool _failed = false;
  bool _noLocation = false;

  @override
  void dispose() {
    for (final c in [_urdu, _english, _lat, _lng]) {
      c.dispose();
    }
    super.dispose();
  }

  double? _number(String? v, double limit) {
    final n = double.tryParse(latinDigits((v ?? '').trim()));
    return n == null || n.abs() > limit ? null : n;
  }

  Future<void> _useLocation() async {
    setState(() => _busy = true);
    final at = await currentPosition();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _noLocation = at == null;
      if (at != null) {
        _lat.text = at.lat.toStringAsFixed(6);
        _lng.text = at.lng.toStringAsFixed(6);
      }
    });
  }

  Future<void> _save() async {
    if (!validateForm(_form)) return;
    setState(() => _busy = true);
    try {
      await widget.repository.saveStop(
        Stop(
          widget.stop?.id ?? '',
          _urdu.text.trim(),
          _english.text.trim(),
          GeoPoint(_number(_lat.text, 90)!, _number(_lng.text, 180)!),
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget name(TextEditingController c, String label) => TextFormField(
      controller: c,
      decoration: InputDecoration(labelText: label),
      validator: (v) => requiredText(context, v),
    );
    Widget number(TextEditingController c, String label, double limit) =>
        TextFormField(
          controller: c,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label),
          validator: (v) =>
              _number(v, limit) == null ? l10n.invalidNumber : null,
        );
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            widget.stop == null ? l10n.addStop : l10n.editStop,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          name(_urdu, l10n.nameUrdu),
          name(_english, l10n.nameEnglish),
          OutlinedButton.icon(
            onPressed: _busy ? null : _useLocation,
            icon: const Icon(Icons.my_location),
            label: Text(l10n.useMyLocation),
          ),
          if (_noLocation) Text(l10n.locationFailed),
          number(_lat, l10n.latitude, 90),
          number(_lng, l10n.longitude, 180),
          if (_failed) const SaveError(),
          FilledButton(onPressed: _busy ? null : _save, child: Text(l10n.save)),
        ],
      ),
    );
  }
}
