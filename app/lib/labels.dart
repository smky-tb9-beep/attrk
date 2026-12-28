import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'models.dart';

extension Labels on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  bool get _urdu => Localizations.localeOf(this).languageCode == 'ur';
  String serviceName(ServiceType s) => _urdu ? s.nameUr : s.nameEn;
  String stopName(Stop? s) =>
      s == null ? l10n.unknownStop : (_urdu ? s.nameUr : s.nameEn);

  String time(int minutes) =>
      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60).format(this);
}
