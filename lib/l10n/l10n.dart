import 'package:flutter/widgets.dart';

// Import file nó vừa đẻ ra nằm kế bên
import 'app_localizations.dart';
export 'app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
