import 'package:flutter/material.dart';
import 'package:project_x/core/theme/app_theme_dimensions.dart';

/// Semantic colors shared by presentation code.
///
/// Palette values follow the approved navy/slate and orange design direction.
/// ThemeExtension adds these tokens to ThemeData and interpolates them when
/// themes change, following Flutter's API contract:
/// https://api.flutter.dev/flutter/material/ThemeExtension-class.html
@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.pageBackground,
    required this.surface,
    required this.surfaceRaised,
    required this.textPrimary,
    required this.textSecondary,
    required this.outline,
    required this.focusRing,
    required this.primary,
    required this.onPrimary,
    required this.selected,
    required this.onSelected,
    required this.successBackground,
    required this.successText,
    required this.warningBackground,
    required this.warningText,
    required this.errorBackground,
    required this.errorText,
    required this.infoBackground,
    required this.infoText,
  });

  final Color pageBackground;
  final Color surface;
  final Color surfaceRaised;
  final Color textPrimary;
  final Color textSecondary;
  final Color outline;
  final Color focusRing;
  final Color primary;
  final Color onPrimary;
  final Color selected;
  final Color onSelected;
  final Color successBackground;
  final Color successText;
  final Color warningBackground;
  final Color warningText;
  final Color errorBackground;
  final Color errorText;
  final Color infoBackground;
  final Color infoText;

  static const light = AppThemeColors(
    pageBackground: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFF2F5F9),
    textPrimary: Color(0xFF152236),
    textSecondary: Color(0xFF43546B),
    outline: Color(0xFF697A8F),
    focusRing: Color(0xFF145BCC),
    primary: Color(0xFFFFAC78),
    onPrimary: Color(0xFF152236),
    selected: Color(0xFFDDEAF8),
    onSelected: Color(0xFF152236),
    successBackground: Color(0xFFE3F4E9),
    successText: Color(0xFF14532D),
    warningBackground: Color(0xFFFFF4D6),
    warningText: Color(0xFF7A4D00),
    errorBackground: Color(0xFFFCE8E8),
    errorText: Color(0xFF8A1C1C),
    infoBackground: Color(0xFFE1F0FF),
    infoText: Color(0xFF0F4C81),
  );

  static const dark = AppThemeColors(
    pageBackground: Color(0xFF1C2633),
    surface: Color(0xFF243241),
    surfaceRaised: Color(0xFF2B3A4B),
    textPrimary: Color(0xFFF1F5FA),
    textSecondary: Color(0xFFB9C8D8),
    outline: Color(0xFF8091A5),
    focusRing: Color(0xFF79C8FF),
    primary: Color(0xFFFFAC78),
    onPrimary: Color(0xFF101820),
    selected: Color(0xFF344355),
    onSelected: Color(0xFFF1F5FA),
    successBackground: Color(0xFF233A2C),
    successText: Color(0xFFB7F0C8),
    warningBackground: Color(0xFF463719),
    warningText: Color(0xFFFFE0A3),
    errorBackground: Color(0xFF4B2828),
    errorText: Color(0xFFFFC7C7),
    infoBackground: Color(0xFF1F3548),
    infoText: Color(0xFFB9DFFF),
  );

  @override
  AppThemeColors copyWith({
    Color? pageBackground,
    Color? surface,
    Color? surfaceRaised,
    Color? textPrimary,
    Color? textSecondary,
    Color? outline,
    Color? focusRing,
    Color? primary,
    Color? onPrimary,
    Color? selected,
    Color? onSelected,
    Color? successBackground,
    Color? successText,
    Color? warningBackground,
    Color? warningText,
    Color? errorBackground,
    Color? errorText,
    Color? infoBackground,
    Color? infoText,
  }) {
    return AppThemeColors(
      pageBackground: pageBackground ?? this.pageBackground,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      outline: outline ?? this.outline,
      focusRing: focusRing ?? this.focusRing,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      selected: selected ?? this.selected,
      onSelected: onSelected ?? this.onSelected,
      successBackground: successBackground ?? this.successBackground,
      successText: successText ?? this.successText,
      warningBackground: warningBackground ?? this.warningBackground,
      warningText: warningText ?? this.warningText,
      errorBackground: errorBackground ?? this.errorBackground,
      errorText: errorText ?? this.errorText,
      infoBackground: infoBackground ?? this.infoBackground,
      infoText: infoText ?? this.infoText,
    );
  }

  @override
  AppThemeColors lerp(covariant AppThemeColors? other, double t) {
    if (other == null) return this;
    return AppThemeColors(
      pageBackground: Color.lerp(pageBackground, other.pageBackground, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      focusRing: Color.lerp(focusRing, other.focusRing, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      selected: Color.lerp(selected, other.selected, t)!,
      onSelected: Color.lerp(onSelected, other.onSelected, t)!,
      successBackground: Color.lerp(
        successBackground,
        other.successBackground,
        t,
      )!,
      successText: Color.lerp(successText, other.successText, t)!,
      warningBackground: Color.lerp(
        warningBackground,
        other.warningBackground,
        t,
      )!,
      warningText: Color.lerp(warningText, other.warningText, t)!,
      errorBackground: Color.lerp(errorBackground, other.errorBackground, t)!,
      errorText: Color.lerp(errorText, other.errorText, t)!,
      infoBackground: Color.lerp(infoBackground, other.infoBackground, t)!,
      infoText: Color.lerp(infoText, other.infoText, t)!,
    );
  }
}

abstract final class AppTheme {
  static const lightColors = AppThemeColors.light;
  static const darkColors = AppThemeColors.dark;

  static final ThemeData lightTheme = _buildTheme(
    lightColors,
    Brightness.light,
  );
  static final ThemeData darkTheme = _buildTheme(darkColors, Brightness.dark);

  static ThemeData _buildTheme(AppThemeColors colors, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: colors.primary,
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      secondary: isDark ? const Color(0xFFB9C8D8) : const Color(0xFF355C7D),
      onSecondary: isDark ? const Color(0xFF1C2633) : const Color(0xFFFFFFFF),
      error: isDark ? const Color(0xFFFFB4AB) : const Color(0xFFA62121),
      onError: isDark ? const Color(0xFF601410) : const Color(0xFFFFFFFF),
      errorContainer: colors.errorBackground,
      onErrorContainer: colors.errorText,
      surface: colors.surface,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      outline: colors.outline,
      outlineVariant: isDark
          ? const Color(0xFF536377)
          : const Color(0xFFAEBACA),
      surfaceContainerLowest: colors.surface,
      surfaceContainerLow: colors.surfaceRaised,
      surfaceContainer: colors.surfaceRaised,
      surfaceContainerHigh: colors.surfaceRaised,
      surfaceContainerHighest: colors.surfaceRaised,
      inverseSurface: isDark
          ? const Color(0xFFE9EEF5)
          : const Color(0xFF25364C),
      onInverseSurface: isDark
          ? const Color(0xFF1C2633)
          : const Color(0xFFFFFFFF),
      inversePrimary: isDark
          ? const Color(0xFF873B0C)
          : const Color(0xFF8A430B),
    );

    return ThemeData(
      brightness: brightness,
      colorScheme: colorScheme,
      extensions: [colors, AppThemeDimensions.standard],
      fontFamily: 'Mulish',
      scaffoldBackgroundColor: colors.pageBackground,
      useMaterial3: true,
    );
  }
}
