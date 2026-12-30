# Esan Ride

Demo app for Attock: customers find rickshaw, bike, loader, home-shifting, car and Suzuki Bolan drivers and call them. All data is made up and resets when the app restarts.

```sh
flutter run                                    # demo, without the map
flutter run --dart-define=MAPS_API_KEY=<key>   # demo, with the map
flutter analyze && flutter test
flutter build apk --release
```

Screens use only the `Repository` interface in `lib/repository.dart`. `main.dart` chooses the implementation.

All wording is in `lib/l10n/app_ur.arb` and `lib/l10n/app_en.arb`. Run `flutter gen-l10n` after a change.
