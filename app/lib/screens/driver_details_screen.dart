import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../call_flow.dart';
import '../call_history.dart';
import '../driver_rules.dart';
import '../labels.dart';
import '../models.dart';
import '../repository.dart';
import '../theme.dart';
import 'form_bits.dart';
import 'report_sheet.dart';
import 'service_look.dart';

class DriverDetailsScreen extends StatefulWidget {
  const DriverDetailsScreen({
    super.key,
    required this.repository,
    required this.driver,
    required this.service,
    required this.stops,
    this.meters = double.infinity,
  });
  final Repository repository;
  final Driver driver;
  final ServiceType service;
  final Map<String, Stop> stops;

  /// Infinite when the distance is unknown.
  final double meters;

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
    unawaited(CallHistory.add(widget.driver, widget.service));
    final result = await _calls.call(widget.driver, widget.service.code);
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
      appBar: AppBar(
        title: Text(l10n.detailsTitle(context.serviceName(widget.service))),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DriverListing(
            driver: asOf(widget.driver, DateTime.now()),
            stops: widget.stops,
            serviceCode: widget.service.code,
            title: context.serviceName(widget.service),
            meters: widget.meters,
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
  const DriverListing({
    super.key,
    required this.driver,
    required this.stops,
    required this.title,
    this.serviceCode,
    this.meters = double.infinity,
  });
  final Driver driver;
  final Map<String, Stop> stops;
  final String title;

  /// Only this service is described. Null describes all of them.
  final String? serviceCode;
  final double meters;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final services = [
      for (final s in driver.services)
        if (serviceCode == null || s.code == serviceCode) s,
    ];
    final look = ServiceLook.of(services.firstOrNull?.code);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        ListingPhoto(
          path: driver.vehiclePhotoPath,
          icon: look.icon,
          art: look.art,
          label: l10n.vehiclePhoto,
          height: 220,
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(title, style: text.titleLarge),
                    if (serviceCode != null) _LivePill(live: driver.isLive),
                  ],
                ),
                Text(l10n.vehicleNo(driver.plate)),
                _driverRow(context),
                const Divider(height: 8),
                if (driver.isLive)
                  _fact(Icons.sensors, context.availability(driver, stops)),
                _fact(
                  Icons.schedule,
                  context.availability(driver.publicView(), stops),
                ),
                if (meters.isFinite)
                  _fact(
                    Icons.near_me_outlined,
                    l10n.distanceAway((meters / 1000).toStringAsFixed(1)),
                  ),
                for (final s in services) ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final d in context.serviceDetails(s))
                        Chip(label: Text(context.joinFacts([d]))),
                    ],
                  ),
                  if (s.details['areas'] case final areas?)
                    _fact(Icons.map_outlined, '${l10n.areasLabel}: $areas'),
                ],
                if (serviceCode != null)
                  _fact(Icons.payments_outlined, l10n.fareNote),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _driverRow(BuildContext context) {
    final l10n = context.l10n;
    final rating = driver.rating;
    return Row(
      spacing: 12,
      children: [
        DriverAvatar(path: driver.photoPath, live: driver.isLive),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(driver.name, style: Theme.of(context).textTheme.titleMedium),
              if (rating == null)
                Text(l10n.noRating)
              else
                Text.rich(
                  TextSpan(
                    children: [
                      const WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Icon(Icons.star, size: 18, color: starAmber),
                      ),
                      TextSpan(
                        text:
                            ' ${rating.toStringAsFixed(1)} '
                            '${l10n.ratingCount('${driver.ratingCount}')}',
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _fact(IconData icon, String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 10,
    children: [
      Icon(icon, size: 20),
      Expanded(child: Text(text)),
    ],
  );
}

class _LivePill extends StatelessWidget {
  const _LivePill({required this.live});
  final bool live;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: live ? colors.primaryContainer : colors.surfaceContainerHighest,
      ),
      child: Text(
        live ? context.l10n.availableNow : context.l10n.offline,
        style: Theme.of(context).textTheme.labelLarge,
      ),
    );
  }
}
