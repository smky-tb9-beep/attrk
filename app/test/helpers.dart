import 'package:esan_ride/demo_repository.dart';
import 'package:esan_ride/l10n/app_localizations.dart';
import 'package:esan_ride/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Shows [screen] with a Back route under it.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  String language = 'en',
}) async {
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(), // Lets one test open several screens.
      locale: Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () =>
              Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => screen)),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

/// Tall enough that lists build every row.
void useTallScreen(WidgetTester tester, {double width = 500}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 5000);
  addTearDown(tester.view.reset);
}

/// A repository that can be switched offline and counts list loads.
class FlakyRepository extends DemoRepository {
  FlakyRepository({super.clock});
  bool offline = false;
  int loads = 0;

  @override
  Future<List<Driver>> listDrivers() async {
    loads++;
    if (offline) throw Exception('offline');
    return super.listDrivers();
  }

  @override
  Future<List<Stop>> stops() async {
    if (offline) throw Exception('offline');
    return super.stops();
  }

  @override
  Future<void> setAvailability(bool available, GeoPoint? position) async {
    if (offline) throw Exception('offline');
    return super.setAvailability(available, position);
  }

  @override
  Future<String> logCall(String driverId, String serviceCode) async {
    if (offline) throw Exception('offline');
    return super.logCall(driverId, serviceCode);
  }
}
