import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';
import 'repository.dart';
import 'screens/home_screen.dart';

class EsanRideApp extends StatefulWidget {
  const EsanRideApp({super.key, required this.repository});
  final Repository repository;

  @override
  State<EsanRideApp> createState() => _EsanRideAppState();
}

class _EsanRideAppState extends State<EsanRideApp> {
  static const _key = 'language';
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      if (mounted) {
        setState(() => _locale = Locale(prefs.getString(_key) ?? 'ur'));
      }
    });
  }

  Future<void> _toggleLanguage() async {
    final code = _locale!.languageCode == 'ur' ? 'en' : 'ur';
    setState(() => _locale = Locale(code));
    await (await SharedPreferences.getInstance()).setString(_key, code);
  }

  @override
  Widget build(BuildContext context) {
    // The saved language loads first, so the wrong one never flashes.
    if (_locale == null) return const SizedBox.shrink();
    return MaterialApp(
      title: 'Esan Ride',
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B6B3A)),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      builder: (context, child) => widget.repository.isDemo
          ? Banner(
              message: 'DEMO',
              location: BannerLocation.bottomStart,
              child: child,
            )
          : child!,
      home: HomeScreen(
        repository: widget.repository,
        onToggleLanguage: _toggleLanguage,
      ),
    );
  }
}
