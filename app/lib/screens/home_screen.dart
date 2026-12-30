import 'package:material_ui/material_ui.dart';

import '../call_flow.dart';
import '../labels.dart';
import '../models.dart';
import '../repository.dart';
import '../theme.dart';
import 'admin_screen.dart';
import 'calls_tab.dart';
import 'driver_list_screen.dart';
import 'driver_screen.dart';
import 'feedback_sheet.dart';
import 'form_bits.dart';
import 'load_error.dart';
import 'service_look.dart';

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
  int _tab = 0;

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

  void _openDriver() => _open(DriverScreen(repository: widget.repository));
  void _openAdmin() => _open(AdminScreen(repository: widget.repository));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: switch (_tab) {
        1 => AppBar(title: Text(l10n.navCalls)),
        2 => AppBar(title: Text(l10n.navProfile)),
        _ => null,
      },
      body: switch (_tab) {
        1 => CallsTab(repository: widget.repository),
        2 => _profile(context),
        _ => DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [Colors.white, Color(0xFFE3F6EC)],
            ),
          ),
          child: SafeArea(child: _home(context)),
        ),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.call_outlined),
            selectedIcon: const Icon(Icons.call),
            label: l10n.navCalls,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }

  Widget _home(BuildContext context) => FutureBuilder(
    future: _services,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) return LoadError(onRetry: _reload);
      final l10n = context.l10n;
      final text = Theme.of(context).textTheme;
      final services = snapshot.data!;
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _header(context),
          const SizedBox(height: 20),
          Row(
            spacing: 8,
            children: [
              Flexible(child: Text(l10n.hello, style: text.bodyLarge)),
              const Icon(Icons.waving_hand, size: 20, color: brandGreen),
            ],
          ),
          Text(l10n.homeTitle, style: text.headlineMedium),
          const SizedBox(height: 4),
          Text(l10n.homeSubtitle, style: text.bodyLarge),
          const SizedBox(height: 20),
          if (services.isEmpty) Text(l10n.noServices),
          for (final s in services)
            _ServiceCard(
              name: context.serviceName(s),
              look: ServiceLook.of(s.code),
              compact: s != services.first,
              onTap: () => _open(
                DriverListScreen(repository: widget.repository, service: s),
              ),
            ),
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: const Icon(Icons.badge, size: 32),
              title: Text(l10n.driverMode),
              subtitle: Text(l10n.driverPitch),
              trailing: const Icon(Icons.chevron_right),
              onTap: _openDriver,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _openAdmin,
            icon: const Icon(Icons.admin_panel_settings),
            label: Text(l10n.adminAccess),
          ),
        ],
      );
    },
  );

  Widget _header(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 12,
    runSpacing: 8,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          Image.asset(
            'assets/art/logo.png',
            width: 40,
            excludeFromSemantics: true,
          ),
          Flexible(
            child: Text(
              context.l10n.appName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ],
      ),
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.place, size: 20, color: brandGreen),
              Flexible(child: Text(context.l10n.cityName)),
            ],
          ),
          OutlinedButton.icon(
            onPressed: widget.onToggleLanguage,
            icon: const Icon(Icons.language),
            label: Text(context.l10n.languageSwitch),
          ),
        ],
      ),
    ],
  );

  Widget _profile(BuildContext context) {
    final l10n = context.l10n;
    Widget row(
      IconData icon,
      String title,
      String? about,
      VoidCallback onTap,
    ) => Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: about == null ? null : Text(about),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        row(
          Icons.language,
          l10n.language,
          l10n.languageSwitch,
          widget.onToggleLanguage,
        ),
        row(Icons.badge, l10n.driverMode, l10n.driverPitch, _openDriver),
        row(Icons.admin_panel_settings, l10n.adminAccess, null, _openAdmin),
      ],
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.name,
    required this.look,
    required this.compact,
    required this.onTap,
  });
  final String name;
  final ServiceLook look;

  /// Every card but the first, so more services fit on the screen.
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final badge = look.badge(l10n);
    final about = look.about(l10n);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: look.border, width: 1.5),
      ),
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [Colors.white, look.tint],
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: compact ? 8 : 12,
            ),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  flex: 2,
                  child: look.art == null
                      ? Icon(look.icon, size: 72, color: brandGreen)
                      : Image.asset(
                          look.art!,
                          height: compact ? 80 : null,
                          excludeFromSemantics: true,
                        ),
                ),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: compact ? 2 : 4,
                    children: [
                      if (badge != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 6,
                            children: [
                              Icon(look.icon, size: 16, color: brandGreen),
                              Flexible(
                                child: Text(badge, style: text.labelMedium),
                              ),
                            ],
                          ),
                        ),
                      Text(
                        name,
                        style: compact ? text.titleMedium : text.titleLarge,
                      ),
                      if (about != null) Text(about),
                    ],
                  ),
                ),
                const CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.arrow_forward, color: brandGreen),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
