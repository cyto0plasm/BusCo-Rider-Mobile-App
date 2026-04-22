import 'package:flutter/material.dart';
import 'package:rider_app/l10n/app_localizations.dart';

extension LocalizationX on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this)!;
}