# Esan Ride Demo Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** An Android demo of Esan Ride showing the full customer, driver and admin flow with made-up Attock data and no server.

**Architecture:** One Flutter app in `app/`. Screens talk only to a `Repository` interface; `DemoRepository` implements it in memory. Sorting, live status, filters and validation are plain Dart functions tested without a UI.

**Tech Stack:** Flutter 3.50.1 / Dart 3.14.0 (installed), `flutter_localizations` with gen-l10n, `geolocator`, `url_launcher`, `shared_preferences`, `image_picker`, `google_maps_flutter`.

**Spec:** `docs/superpowers/specs/2026-12-28-esan-ride-design.md` (phase 1 only)

## Global Constraints

- Android only. Project name `esan_ride`, organisation `pk.esanride`.
- Urdu is the default language, with an English switch. Every visible string is in both `app_ur.arb` and `app_en.arb`.
- Screens never import `demo_repository.dart`; only `main.dart` does.
- A permanent "DEMO" label is visible on every screen.
- Demo Call never opens the dialer.
- Live means Available and heard from within 5 minutes.
- A position is exposed only while the driver is live.
- State uses `StatefulWidget` and constructor-passed `Repository`. No state-management package.
- No booking, payment, fares, ads, Featured spots, document uploads or Supabase code.
- Run `flutter analyze` and the task's tests at the same time, from `app/`.

## Review Focus

1. Phone typed as `+92 300 1234567`, with dashes, or in Urdu digits: accepted and saved as `03001234567` (Task 1).
2. Location permission refused, permanently refused, or GPS off: the stop picker appears, never an endless spinner (Task 4).
3. Call tapped twice quickly: one call record and one follow-up question (Task 5).
4. Saved list opened offline an hour later: nobody is shown as live (Task 3).
5. Large system font with long Urdu names: no overflow on the list card (Task 4).

## Files

| File in `app/lib/` | Responsibility |
|---|---|
| `main.dart` | Creates the repository and starts the app |
| `app.dart` | Theme, language, DEMO label |
| `l10n/app_ur.arb`, `l10n/app_en.arb` | All wording |
| `models.dart` | Data classes with JSON |
| `driver_rules.dart` | Live status, distance, sorting, filters, phone and PIN checks |
| `repository.dart` | `Repository` interface and `ValidationException` |
| `demo_repository.dart`, `demo_data.dart` | In-memory implementation and made-up data |
| `list_cache.dart` | Last driver list saved on the phone |
| `call_flow.dart` | Call tap, dialer or demo message, pending follow-up |
| `screens/home_screen.dart`, `driver_list_screen.dart`, `driver_details_screen.dart`, `feedback_sheet.dart`, `report_sheet.dart` | Customer |
| `screens/driver_screen.dart` | Driver |
| `screens/admin_screen.dart`, `driver_form_screen.dart` | Admin |
| `screens/driver_map.dart` | Map view |

Tests mirror these names in `app/test/`.

---

### Task 1: Project, models and rules

**Files:** Create the project, `models.dart`, `driver_rules.dart`; test `driver_rules_test.dart`, `models_test.dart`

**Produces:**

```dart
class GeoPoint { final double lat, lng; }
class ServiceType { final String code, nameUr, nameEn; final bool enabled; }
class Stop { final String id, nameUr, nameEn; final GeoPoint position; }
class DriverService { final String code; final Map<String, dynamic> details; }
enum DriverStatus { pending, approved, hidden }
class Driver {
  final String id, stopId, name, phone, plate;
  final String? photoPath, vehiclePhotoPath;
  final int startMinutes, endMinutes; // minutes after midnight
  final DriverStatus status;
  final DateTime? consentDate, lastSeen;
  final List<DriverService> services;
  final double? rating;
  final bool isLive;
  final GeoPoint? livePosition;
}
class Complaint { final String id, driverId, phone, message; final bool resolved; final DateTime createdAt; }
class DriverFilter { final int? minCapacityKg, minHelpers; final bool? covered, helper, packing; final String? vehicleType; }

bool isLive({required bool available, required DateTime? lastSeen, required DateTime now});
double distanceMeters(GeoPoint a, GeoPoint b);
List<Driver> sortDrivers(List<Driver> drivers, Map<String, Stop> stops, GeoPoint from);
bool matchesFilter(DriverService service, DriverFilter filter);
String? normalizePhone(String input); // null when invalid
bool isValidPin(String pin);
```

All models have `toJson`/`fromJson`; `Driver` also has `copyWith`. Service codes: `rickshaw`, `loader`, `shifting`. Detail keys: `seats`; `capacityKg`, `covered`, `helper`; `vehicleType` (`pickup`, `shehzore`, `truck`), `size`, `helpers`, `packing`, `areas`.

- [ ] **Step 1:** From the project root run `git init`, then `flutter create --platforms=android --org pk.esanride --project-name esan_ride app`. In `app/` run `flutter pub add geolocator url_launcher shared_preferences image_picker google_maps_flutter intl "flutter_localizations:{sdk: flutter}"`. Delete the generated counter test.
- [ ] **Step 2:** Write failing tests:

```dart
test('live up to 5 minutes, not after', () {
  final now = DateTime(2026, 1, 1, 12);
  bool at(Duration d, {bool on = true}) =>
      isLive(available: on, lastSeen: now.subtract(d), now: now);
  expect(at(const Duration(minutes: 5)), isTrue);
  expect(at(const Duration(minutes: 5, seconds: 1)), isFalse);
  expect(at(Duration.zero, on: false), isFalse);
  expect(isLive(available: true, lastSeen: null, now: now), isFalse);
});
test('phone formats', () {
  for (final s in ['03001234567', '+92 300 1234567', '0300-1234567', '۰۳۰۰۱۲۳۴۵۶۷']) {
    expect(normalizePhone(s), '03001234567');
  }
  for (final s in ['', '12345', '0300123456', 'abc']) {
    expect(normalizePhone(s), isNull);
  }
});
test('pin is at least 6 digits', () {
  expect(isValidPin('123456'), isTrue);
  expect(isValidPin('12345'), isFalse);
  expect(isValidPin('12345a'), isFalse);
});
```

  Also: `live drivers come before nearer offline drivers`; `offline driver uses his stop position`; `driver with an unknown stop sorts last without throwing`; `loader filter by capacity, covered, helper`; `shifting filter by vehicle type, helpers, packing`; `empty filter matches all`; `Driver survives a JSON round trip`.
- [ ] **Step 3:** Run `flutter test test/driver_rules_test.dart test/models_test.dart`. Expected: compile failure.
- [ ] **Step 4:** Implement both files. `distanceMeters` uses `Geolocator.distanceBetween`.
- [ ] **Step 5:** Run again. Expected: all pass.
- [ ] **Step 6:** Commit `feat: add project, models and driver rules`.

### Task 2: Repository and demo data

**Files:** Create `repository.dart`, `demo_repository.dart`, `demo_data.dart`; test `demo_repository_test.dart`

**Produces:**

```dart
class ValidationException implements Exception { final String code; }
// codes: consent_required, invalid_phone, invalid_pin, position_required

abstract interface class Repository {
  bool get isDemo;
  Future<List<ServiceType>> services({bool includeDisabled = false});
  Future<List<Stop>> stops();
  Future<List<Driver>> listDrivers();
  Future<String> logCall(String driverId, String serviceCode);
  Future<void> submitFeedback(String callId, {required bool gotRide, int? rating, String? comment, String? phone});
  Future<void> reportDriver(String driverId, {required String message, required String phone});
  Future<Driver> ownListing();
  Future<void> setAvailability(bool available, GeoPoint? position);
  Future<List<Driver>> allDrivers();
  Future<void> saveDriver(Driver driver); // empty id means new
  Future<void> setDriverPin(String driverId, String pin);
  Future<void> saveStop(Stop stop);
  Future<void> setServiceEnabled(String code, bool enabled);
  Future<List<Complaint>> complaints();
  Future<void> resolveComplaint(String id);
}
class DemoRepository implements Repository { DemoRepository({DateTime Function()? clock}); }
```

- [ ] **Step 1:** Write failing tests, named:
  - `listDrivers returns only approved drivers in enabled services`
  - `listDrivers hides consentDate, and hides livePosition and lastSeen of offline drivers`
  - `driver stops being live after 5 minutes` (moves the injected clock)
  - `approving without consentDate throws consent_required`
  - `saveDriver normalizes the phone and rejects a bad one`
  - `rating without a valid phone throws invalid_phone; gotRide alone does not need one`
  - `going available without a position throws position_required`
  - `disabling a service hides it from services() but not from includeDisabled`
  - `a report appears in complaints and can be resolved`
- [ ] **Step 2:** Run `flutter test test/demo_repository_test.dart`. Expected: compile failure.
- [ ] **Step 3:** Implement. Demo data: 5 Attock stops with approximate positions, 10 rickshaw, 5 loader and 3 shifting drivers, about half live, one pending, one offering two services. Plates start `DEMO-`. No photo files; screens show an icon when a path is null. Demo live drivers are refreshed on each `listDrivers()` call, except the one used by the driver screen, so the demo does not go stale.
- [ ] **Step 4:** Run again. Expected: all pass.
- [ ] **Step 5:** Commit `feat: add repository and demo data`.

### Task 3: App shell, language, home and saved list

**Files:** Create `main.dart`, `app.dart`, `l10n.yaml`, both ARB files, `list_cache.dart`, `home_screen.dart`; test `app_test.dart`, `list_cache_test.dart`

**Consumes:** `Repository`, models

**Produces:** `EsanRideApp({required Repository repository})`; `ListCache.save(List<Driver>, List<Stop>)` and `ListCache.load()` returning `Future<({List<Driver> drivers, List<Stop> stops, DateTime savedAt})?>`

- [ ] **Step 1:** Write failing tests:
  - `starts in Urdu, right to left, with DEMO label and three services`
  - `switching to English changes text and direction, and is remembered`
  - `disabled service is not shown`
  - `cached drivers load with isLive false and livePosition null`
  - `corrupt cache returns null`
- [ ] **Step 2:** Run both files. Expected: compile failure.
- [ ] **Step 3:** Implement. Save language and list with `shared_preferences`. The DEMO label is a Material `Banner` in `MaterialApp.builder`. Home links to Driver and Admin.
- [ ] **Step 4:** Run again. Expected: all pass.
- [ ] **Step 5:** Commit `feat: add app shell, languages and saved list`.

### Task 4: Driver list and filters

**Files:** Create `driver_list_screen.dart`; modify `home_screen.dart`, `AndroidManifest.xml`; test `driver_list_screen_test.dart`

**Consumes:** `sortDrivers`, `matchesFilter`, `ListCache`, `Repository`

**Produces:** `DriverListScreen({required Repository repository, required ServiceType service, Future<GeoPoint?> Function()? locate})`. `locate` returns null for every failure.

- [ ] **Step 1:** Write failing tests:
  - `live card shows Live now and minutes; offline card shows stop and timings`
  - `null location shows the stop picker, and choosing a stop shows the list`
  - `loader and shifting show their filters; rickshaw shows none`
  - `no match shows a message and Clear filters`
  - `repository error shows the saved list with its time and no live labels`
  - `repository error with no saved list shows Retry`
  - `refreshes after 60 seconds while visible and stops after leaving`
  - `no overflow at 320 px wide, text scale 2.0, long Urdu name`
- [ ] **Step 2:** Run the file. Expected: compile failure.
- [ ] **Step 3:** Implement. Default `locate` checks service and permission, with a 10 second limit. Add fine and coarse location permissions to the manifest. Pull-down also refreshes.
- [ ] **Step 4:** Run again. Expected: all pass.
- [ ] **Step 5:** Commit `feat: add driver list with filters and offline view`.

### Task 5: Details, call, follow-up and report

**Files:** Create `call_flow.dart`, `driver_details_screen.dart`, `feedback_sheet.dart`, `report_sheet.dart`; modify `app.dart`, `driver_list_screen.dart`, manifest; test `call_flow_test.dart`, `driver_details_screen_test.dart`

**Produces:**

```dart
enum CallResult { demoMessage, dialerOpened, showNumber }
class PendingFollowUp { final String callId, driverName, serviceCode; final DateTime tappedAt; }
class CallFlow {
  CallFlow(Repository repository, {Future<bool> Function(Uri)? launch, DateTime Function()? clock});
  Future<CallResult> call(Driver driver, String serviceCode);
  Future<PendingFollowUp?> takeDueFollowUp(); // removes it, so it is asked once
}
```

- [ ] **Step 1:** Write failing tests:
  - `demo call never launches the dialer`
  - `non-demo call launches tel: with the phone number`
  - `dialer opens even when logCall throws`
  - `failed launch returns showNumber`
  - `two quick taps log one call`
  - `follow-up is due after the delay, and only once`
  - `rating asks for a phone number; skipping the rating does not`
  - `shifting asks "Did the job get done?"`
  - `report needs a message and a valid phone`
- [ ] **Step 2:** Run both files. Expected: compile failure.
- [ ] **Step 3:** Implement. The follow-up delay is 30 minutes, or **1 minute when `isDemo`** so it can be shown in a meeting. Check on start and on resume. Save the pending follow-up with `shared_preferences`; feedback for a call lost in a demo restart is accepted silently. Add the `tel` query to the manifest.
- [ ] **Step 4:** Run again. Expected: all pass.
- [ ] **Step 5:** Commit `feat: add calling, feedback and reports`.

### Task 6: Driver screen

**Files:** Create `driver_screen.dart`; modify `home_screen.dart`; test `driver_screen_test.dart`

**Produces:** `DriverScreen({required Repository repository})`

- [ ] **Step 1:** Write failing tests: `switching to Available makes the driver live in listDrivers`; `switching to Busy removes live status`; `failed update shows Not visible to customers and keeps the old switch position`; `listing has no edit controls`.
- [ ] **Step 2:** Run the file. Expected: compile failure.
- [ ] **Step 3:** Implement. The demo sends the driver's stop as his position, repeating every 2 minutes while the screen is open. Real GPS sharing is phase 2.
- [ ] **Step 4:** Run again. Expected: all pass.
- [ ] **Step 5:** Commit `feat: add driver screen`.

### Task 7: Admin screens

**Files:** Create `admin_screen.dart`, `driver_form_screen.dart`; modify `home_screen.dart`; test `admin_screen_test.dart`, `driver_form_screen_test.dart`

**Produces:** `AdminScreen({required Repository repository})` with tabs Drivers, Stops, Services, Complaints; `DriverFormScreen({required Repository repository, Driver? driver})`

- [ ] **Step 1:** Write failing tests:
  - `new approved driver appears in the customer list`
  - `approving without consent date shows an error and keeps the typed data`
  - `form shows detail fields only for the ticked services`
  - `form needs name, phone, plate, stop and at least one service`
  - `hiding a driver removes him from the customer list`
  - `switching a service off removes it from Home`
  - `PIN of 5 digits is refused`
  - `adding a stop makes it selectable`
  - `resolving a complaint marks it resolved`
- [ ] **Step 2:** Run both files. Expected: compile failure.
- [ ] **Step 3:** Implement. Photos use `image_picker` with the camera; cancelling keeps the old photo. The stop form has "Use my location" and editable position fields.
- [ ] **Step 4:** Run again. Expected: all pass.
- [ ] **Step 5:** Commit `feat: add admin screens`.

### Task 8: Map view and full check

**Files:** Create `driver_map.dart`; modify `driver_list_screen.dart`, `android/app/build.gradle.kts`, manifest; test `driver_list_screen_test.dart`

**Produces:** `DriverMap({required List<Driver> drivers, required Map<String, Stop> stops, required GeoPoint center, required void Function(Driver) onTap})`

- [ ] **Step 1:** Write failing tests: `map button is hidden without MAPS_API_KEY`; `map button is shown when mapsEnabled is true`. Add `bool mapsEnabled` to `DriverListScreen`, defaulting to whether the `MAPS_API_KEY` dart-define is non-empty.
- [ ] **Step 2:** Run the file. Expected: the new tests fail.
- [ ] **Step 3:** Implement. Gradle reads the same dart-define for the manifest, so the key is never stored in the project. Live and offline markers use different colours.
- [ ] **Step 4:** At the same time, run `flutter analyze` and the full `flutter test`. Expected: no issues, all pass.
- [ ] **Step 5:** Run `flutter build apk --release`. Expected: an APK in `build/app/outputs/flutter-apk/`.
- [ ] **Step 6:** Run the app on an Android emulator. Walk through customer, driver and admin flows in Urdu and English, with screenshots. Without a Maps key, report the map view as **not tested**.
- [ ] **Step 7:** Commit `feat: add map view and finish demo`.
