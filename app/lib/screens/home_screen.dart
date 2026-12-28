import 'package:material_ui/material_ui.dart';

import '../call_flow.dart';
import '../labels.dart';
import '../models.dart';
import '../repository.dart';
import 'admin_screen.dart';
import 'driver_list_screen.dart';
import 'driver_screen.dart';
import 'feedback_sheet.dart';
import 'form_bits.dart';
import 'load_error.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.repository,
    required this.onToggleLanguage,
  });
  final Repository repository;
  final VoidCallback onToggleLanguage;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final _calls = CallFlow(widget.repository);
  late final AppLifecycleListener _lifecycle;
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _askFollowUp);
    WidgetsBinding.instance.addPostFrameCallback((_) => _askFollowUp());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _askFollowUp() async {
    if (_asking) return;
    _asking = true;
    final due = await _calls.takeDueFollowUp();
    if (due != null && mounted) {
      await showFormSheet<void>(
        context,
        FeedbackSheet(repository: widget.repository, followUp: due),
      );
    }
    _asking = false;
  }

  late Future<List<ServiceType>> _services = widget.repository.services();

  void _reload() => setState(() {
    _services = widget.repository.services();
  });

  Future<void> _open(Widget screen) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    // The admin may have switched a service on or off.
    if (!mounted) return;
    _reload();
    await _askFollowUp();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          TextButton.icon(
            onPressed: widget.onToggleLanguage,
            icon: const Icon(Icons.language),
            label: Text(l10n.otherLanguage),
          ),
        ],
      ),
      body: FutureBuilder(
        future: _services,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) return LoadError(onRetry: _reload);
          final services = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(l10n.homeTitle, style: text.headlineMedium),
              const SizedBox(height: 4),
              Text(l10n.homeSubtitle, style: text.bodyLarge),
              const SizedBox(height: 20),
              if (services.isEmpty) Text(l10n.noServices),
              for (final s in services)
                _ServiceCard(
                  name: context.serviceName(s),
                  code: s.code,
                  onTap: () => _open(
                    DriverListScreen(repository: widget.repository, service: s),
                  ),
                ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () =>
                    _open(DriverScreen(repository: widget.repository)),
                icon: const Icon(Icons.badge),
                label: Text(l10n.driverMode),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () =>
                    _open(AdminScreen(repository: widget.repository)),
                icon: const Icon(Icons.admin_panel_settings),
                label: Text(l10n.adminMode),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.name,
    required this.code,
    required this.onTap,
  });
  final String name, code;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.primaryContainer,
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        minTileHeight: 96,
        iconColor: colors.onPrimaryContainer,
        textColor: colors.onPrimaryContainer,
        leading: Icon(switch (code) {
          rickshaw => Icons.electric_rickshaw,
          loader => Icons.local_shipping,
          shifting => Icons.home_work,
          _ => Icons.directions_car,
        }, size: 40),
        title: Text(name, style: Theme.of(context).textTheme.titleLarge),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
