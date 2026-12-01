import 'package:flutter/material.dart';
import 'package:project_x/l10n/app_localizations.dart';
import 'package:project_x/core/theme/app_theme.dart';
import 'package:project_x/core/theme/app_theme_dimensions.dart';

extension AppBuildContextExtensions on BuildContext {
  AppThemeColors get colors => Theme.of(this).extension<AppThemeColors>()!;

  AppThemeDimensions get dimensions =>
      Theme.of(this).extension<AppThemeDimensions>()!;

  TextTheme get textTheme => Theme.of(this).textTheme;

  AppLocalizations get l10n => AppLocalizations.of(this);
}
