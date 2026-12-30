import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../driver_rules.dart';
import '../labels.dart';
import '../models.dart';
import '../repository.dart';
import 'form_bits.dart';
import 'load_error.dart';

/// Adds a driver, or edits [driver].
class DriverFormScreen extends StatefulWidget {
  const DriverFormScreen({super.key, required this.repository, this.driver});
  final Repository repository;
  final Driver? driver;

  @override
  State<DriverFormScreen> createState() => _DriverFormScreenState();
}

class _DriverFormScreenState extends State<DriverFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.driver?.name);
  late final _phone = TextEditingController(text: widget.driver?.phone);
  late final _plate = TextEditingController(text: widget.driver?.plate);
  late String? _stopId = widget.driver?.stopId;
  late int _start = widget.driver?.startMinutes ?? 8 * 60;
  late int _end = widget.driver?.endMinutes ?? 20 * 60;
  late DriverStatus _status = widget.driver?.status ?? DriverStatus.pending;
  late DateTime? _consent = widget.driver?.consentDate;
  late String? _photo = widget.driver?.photoPath;
  late String? _vehiclePhoto = widget.driver?.vehiclePhotoPath;

  /// Ticked services. Details of an unticked one are kept until leaving.
  late final Set<String> _ticked = {
    for (final s in widget.driver?.services ?? const <DriverService>[]) s.code,
  };
  late final Map<String, Map<String, dynamic>> _details = {
    for (final s in widget.driver?.services ?? const <DriverService>[])
      s.code: {...s.details},
  };

  List<ServiceType>? _services;
  List<Stop> _stops = [];
  bool _loadFailed = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _plate.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final services = await widget.repository.services(includeDisabled: true);
      final stops = await widget.repository.stops();
      if (!mounted) return;
      setState(() {
        _loadFailed = false;
        _services = services;
        _stops = stops;
        if (!stops.any((s) => s.id == _stopId)) _stopId = null;
      });
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  Map<String, dynamic> _detailsOf(String code) => _details.putIfAbsent(
    code,
    () => switch (code) {
      bike => {'helmet': false},
      loader => {'covered': false, 'helper': false},
      shifting => {'vehicleType': vehicleTypes.first, 'packing': false},
      _ => {},
    },
  );

  Future<void> _save() async {
    if (!validateForm(_form)) return;
    _form.currentState!.save();
    setState(() {
      _saving = true;
      _error = null;
    });
    final old = widget.driver;
    try {
      await widget.repository.saveDriver(
        Driver(
          id: old?.id ?? '',
          stopId: _stopId!,
          name: _name.text.trim(),
          phone: _phone.text,
          plate: _plate.text.trim(),
          photoPath: _photo,
          vehiclePhotoPath: _vehiclePhoto,
          startMinutes: _start,
          endMinutes: _end,
          status: _status,
          consentDate: _consent,
          services: [
            for (final code in _ticked) DriverService(code, _detailsOf(code)),
          ],
          rating: old?.rating,
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      final l10n = context.l10n;
      setState(() {
        _saving = false;
        _error = e is ValidationException && e.code == 'consent_required'
            ? l10n.consentRequired
            : l10n.saveError;
      });
    }
  }

  Future<void> _takePhoto(ValueChanged<String> onTaken) async {
    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1280,
        imageQuality: 80,
      );
      // Null when cancelled: the old photo stays.
      if (photo != null && mounted) setState(() => onTaken(photo.path));
    } catch (_) {
      if (mounted) showMessage(context, context.l10n.cameraError);
    }
  }

  Future<void> _pickTime(int minutes, ValueChanged<int> onPicked) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (t != null) setState(() => onPicked(t.hour * 60 + t.minute));
  }

  Future<void> _pickConsent() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _consent ?? now,
      firstDate: DateTime(2026),
      lastDate: now,
    );
    if (date != null) setState(() => _consent = date);
  }

  Future<void> _setPin() async {
    final saved = await showFormSheet<bool>(
      context,
      _PinSheet(repository: widget.repository, driverId: widget.driver!.id),
    );
    if (saved == true && mounted) showMessage(context, context.l10n.pinSaved);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.driver == null ? l10n.addDriver : l10n.editDriver),
      ),
      body: _loadFailed
          ? LoadError(onRetry: _load)
          : _services == null
          ? const Center(child: CircularProgressIndicator())
          // Not a ListView: fields scrolled out of one are never validated.
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(key: _form, child: _fields(context)),
            ),
    );
  }

  Widget _fields(BuildContext context) {
    final l10n = context.l10n;
    final titles = Theme.of(context).textTheme.titleMedium;
    final consent = _consent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            _photoBox(
              l10n.driverPhoto,
              Icons.person,
              _photo,
              (p) => _photo = p,
            ),
            _photoBox(
              l10n.vehiclePhoto,
              Icons.local_shipping,
              _vehiclePhoto,
              (p) => _vehiclePhoto = p,
            ),
          ],
        ),
        TextFormField(
          controller: _name,
          decoration: InputDecoration(labelText: l10n.nameLabel),
          validator: (v) => requiredText(context, v),
        ),
        PhoneField(controller: _phone, label: l10n.phoneLabel),
        TextFormField(
          controller: _plate,
          decoration: InputDecoration(labelText: l10n.plate),
          validator: (v) => requiredText(context, v),
        ),
        DropdownButtonFormField<String>(
          initialValue: _stopId,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.stopLabel),
          items: [
            for (final s in _stops)
              DropdownMenuItem(value: s.id, child: Text(context.stopName(s))),
          ],
          onChanged: (v) => _stopId = v,
          validator: (v) => v == null ? l10n.required : null,
        ),
        _pickRow(
          l10n.startTime,
          context.time(_start),
          Icons.schedule,
          () => _pickTime(_start, (m) => _start = m),
        ),
        _pickRow(
          l10n.endTime,
          context.time(_end),
          Icons.schedule,
          () => _pickTime(_end, (m) => _end = m),
        ),
        Text(l10n.servicesOffered, style: titles),
        FormField<void>(
          validator: (_) => _ticked.isEmpty ? l10n.chooseService : null,
          builder: (state) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final s in _services!) ...[
                CheckboxListTile(
                  title: Text(context.serviceName(s)),
                  value: _ticked.contains(s.code),
                  onChanged: (on) => setState(
                    () => on! ? _ticked.add(s.code) : _ticked.remove(s.code),
                  ),
                ),
                if (_ticked.contains(s.code))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: _detailFields(context, s.code),
                  ),
              ],
              if (state.errorText case final text?)
                Text(
                  text,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
        Text(l10n.statusLabel, style: titles),
        SegmentedButton<DriverStatus>(
          segments: [
            for (final s in DriverStatus.values)
              ButtonSegment(value: s, label: Text(statusName(context, s))),
          ],
          selected: {_status},
          onSelectionChanged: (s) => setState(() => _status = s.single),
        ),
        _pickRow(
          l10n.consentDate,
          consent == null
              ? l10n.notSigned
              : MaterialLocalizations.of(context).formatMediumDate(consent),
          Icons.draw,
          _pickConsent,
        ),
        if (widget.driver != null)
          OutlinedButton.icon(
            onPressed: _setPin,
            icon: const Icon(Icons.pin),
            label: Text(l10n.setPin),
          ),
        if (_error case final text?)
          Text(
            text,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        FilledButton(onPressed: _saving ? null : _save, child: Text(l10n.save)),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _photoBox(
    String label,
    IconData icon,
    String? path,
    ValueChanged<String> onTaken,
  ) => Expanded(
    child: Column(
      children: [
        ListingPhoto(path: path, icon: icon, label: label),
        Text(label, textAlign: TextAlign.center),
        TextButton.icon(
          onPressed: () => _takePhoto(onTaken),
          icon: const Icon(Icons.photo_camera),
          label: Text(context.l10n.takePhoto),
        ),
      ],
    ),
  );

  Widget _pickRow(
    String label,
    String value,
    IconData icon,
    VoidCallback onTap,
  ) => ListTile(
    shape: RoundedRectangleBorder(
      side: BorderSide(color: Theme.of(context).colorScheme.outline),
      borderRadius: BorderRadius.circular(4),
    ),
    leading: Icon(icon),
    title: Text(label),
    subtitle: Text(value),
    onTap: onTap,
  );

  Widget _detailFields(BuildContext context, String code) {
    final l10n = context.l10n;
    final d = _detailsOf(code);

    Widget number(String key, String label) => TextFormField(
      key: ValueKey('$code.$key'),
      initialValue: d[key]?.toString(),
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label),
      validator: (v) {
        final n = int.tryParse(latinDigits((v ?? '').trim()));
        return n == null || n < 0 ? l10n.invalidNumber : null;
      },
      onChanged: (v) => d[key] = int.tryParse(latinDigits(v.trim())),
    );
    Widget words(String key, String label) => TextFormField(
      key: ValueKey('$code.$key'),
      initialValue: d[key]?.toString(),
      decoration: InputDecoration(labelText: label),
      validator: (v) => requiredText(context, v),
      onChanged: (v) => d[key] = v.trim(),
    );
    Widget toggle(String key, String label) => SwitchListTile(
      title: Text(label),
      value: d[key] == true,
      onChanged: (on) => setState(() => d[key] = on),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: switch (code) {
        rickshaw || car || bolan => [number('seats', l10n.seatsLabel)],
        bike => [toggle('helmet', l10n.helmet)],
        loader => [
          number('capacityKg', l10n.capacityLabel),
          toggle('covered', l10n.covered),
          toggle('helper', l10n.helper),
        ],
        shifting => [
          DropdownButtonFormField<String>(
            initialValue: d['vehicleType'],
            decoration: InputDecoration(labelText: l10n.vehicleType),
            items: [
              for (final t in vehicleTypes)
                DropdownMenuItem(value: t, child: Text(context.vehicleName(t))),
            ],
            onChanged: (v) => d['vehicleType'] = v,
          ),
          words('size', l10n.sizeLabel),
          number('helpers', l10n.helpersLabel),
          toggle('packing', l10n.packing),
          words('areas', l10n.areasLabel),
        ],
        _ => const [],
      },
    );
  }
}

String statusName(BuildContext context, DriverStatus s) => switch (s) {
  DriverStatus.pending => context.l10n.statusPending,
  DriverStatus.approved => context.l10n.statusApproved,
  DriverStatus.hidden => context.l10n.statusHidden,
};

/// Pops true when the PIN was saved.
class _PinSheet extends StatefulWidget {
  const _PinSheet({required this.repository, required this.driverId});
  final Repository repository;
  final String driverId;

  @override
  State<_PinSheet> createState() => _PinSheetState();
}

class _PinSheetState extends State<_PinSheet> {
  final _pin = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    try {
      await widget.repository.setDriverPin(
        widget.driverId,
        latinDigits(_pin.text.trim()),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      final l10n = context.l10n;
      setState(
        () => _error = e is ValidationException
            ? l10n.invalidPin
            : l10n.saveError,
      );
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      TextFormField(
        controller: _pin,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: context.l10n.pinLabel,
          errorText: _error,
        ),
      ),
      FilledButton(onPressed: _save, child: Text(context.l10n.save)),
    ],
  );
}
