import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../call_flow.dart';
import '../driver_rules.dart';
import '../labels.dart';
import '../models.dart';
import '../repository.dart';
import 'form_bits.dart';
import 'report_sheet.dart';

class DriverDetailsScreen extends StatefulWidget {
  const DriverDetailsScreen({
    super.key,
    required this.repository,
    required this.driver,
    required this.serviceCode,
    required this.stops,
  });
  final Repository repository;
  final Driver driver;
  final String serviceCode;
  final Map<String, Stop> stops;

  @override
  State<DriverDetailsScreen> createState() => _DriverDetailsScreenState();
}

class _DriverDetailsScreenState extends State<DriverDetailsScreen> {
  late final _calls = CallFlow(widget.repository);
  bool _calling = false;
  late final Timer _timer;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Rebuilding is enough: asOf() drops a live status that has run out.
    void refresh() => setState(() {});
    _lifecycle = AppLifecycleListener(onResume: refresh);
    _timer = Timer.periodic(const Duration(seconds: 60), (_) => refresh());
  }

  @override
  void dispose() {
    _timer.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _call() async {
    setState(() => _calling = true);
    final result = await _calls.call(widget.driver, widget.serviceCode);
    if (!mounted) return;
    if (result != CallResult.dialerOpened) {
      final l10n = context.l10n;
      final demo = result == CallResult.demoMessage;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: demo ? Text(l10n.demoCallTitle) : null,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(demo ? l10n.demoCallBody : l10n.cannotDial),
              if (!demo)
                SelectableText(
                  widget.driver.phone,
                  textDirection: TextDirection.ltr,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.ok),
            ),
          ],
        ),
      );
    }
    if (mounted) setState(() => _calling = false);
  }

  Future<void> _report() async {
    final sent = await showFormSheet<bool>(
      context,
      ReportSheet(repository: widget.repository, driverId: widget.driver.id),
    );
    if (sent == true && mounted) {
      showMessage(context, context.l10n.reportSent);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(widget.driver.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DriverListing(
            driver: asOf(widget.driver, DateTime.now()),
            stops: widget.stops,
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: _report,
            icon: const Icon(Icons.flag_outlined),
            label: Text(l10n.report),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            textStyle: Theme.of(context).textTheme.titleLarge,
          ),
          onPressed: _calling ? null : _call,
          icon: const Icon(Icons.call),
          label: Text(l10n.call),
        ),
      ),
    );
  }
}

/// Everything public about a driver. Also shown on the driver's own screen.
class DriverListing extends StatelessWidget {
  const DriverListing({super.key, required this.driver, required this.stops});
  final Driver driver;
  final Map<String, Stop> stops;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rating = driver.rating;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: ListingPhoto(
                path: driver.photoPath,
                icon: Icons.person,
                label: l10n.driverPhoto,
              ),
            ),
            Expanded(
              child: ListingPhoto(
                path: driver.vehiclePhotoPath,
                icon: Icons.local_shipping,
                label: l10n.vehiclePhoto,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ListTile(
          leading: Icon(driver.isLive ? Icons.sensors : Icons.schedule),
          title: Text(context.availability(driver, stops)),
        ),
        ListTile(
          leading: const Icon(Icons.pin),
          title: Text('${l10n.plate}: ${driver.plate}'),
        ),
        ListTile(
          leading: const Icon(Icons.star),
          title: Text(rating?.toStringAsFixed(1) ?? l10n.noRating),
        ),
        for (final s in driver.services)
          ListTile(
            leading: const Icon(Icons.check_circle_outline),
            title: Text(context.joinFacts(context.serviceDetails(s))),
            subtitle: s.details['areas'] == null
                ? null
                : Text('${l10n.areasLabel}: ${s.details['areas']}'),
          ),
      ],
    );
  }
}
