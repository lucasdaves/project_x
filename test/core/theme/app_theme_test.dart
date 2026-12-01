import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_x/l10n/app_localizations.dart';
import 'package:project_x/core/theme/app_theme.dart';
import 'package:project_x/core/theme/app_theme_dimensions.dart';
import 'package:project_x/core/theme/build_context_extensions.dart';

void main() {
  group('AppTheme semantic colors', () {
    test('light and dark text pairs meet WCAG AA contrast', () {
      for (final colors in [AppTheme.lightColors, AppTheme.darkColors]) {
        expectContrast(colors.textPrimary, colors.pageBackground, 4.5);
        expectContrast(colors.textSecondary, colors.pageBackground, 4.5);
        expectContrast(colors.textPrimary, colors.surface, 4.5);
        expectContrast(colors.textSecondary, colors.surface, 4.5);
        expectContrast(colors.textPrimary, colors.surfaceRaised, 4.5);
        expectContrast(colors.textSecondary, colors.surfaceRaised, 4.5);
        expectContrast(colors.onPrimary, colors.primary, 4.5);
        expectContrast(colors.onSelected, colors.selected, 4.5);
        expectContrast(colors.successText, colors.successBackground, 4.5);
        expectContrast(colors.warningText, colors.warningBackground, 4.5);
        expectContrast(colors.errorText, colors.errorBackground, 4.5);
        expectContrast(colors.infoText, colors.infoBackground, 4.5);
        expectContrast(colors.outline, colors.pageBackground, 3);
        expectContrast(colors.focusRing, colors.pageBackground, 3);
      }
    });

    test('builds distinct Material themes for light and dark modes', () {
      expect(AppTheme.lightTheme.brightness, Brightness.light);
      expect(AppTheme.darkTheme.brightness, Brightness.dark);
      expect(
        AppTheme.lightTheme.extension<AppThemeColors>()?.pageBackground,
        AppTheme.lightColors.pageBackground,
      );
      expect(
        AppTheme.darkTheme.extension<AppThemeColors>()?.pageBackground,
        AppTheme.darkColors.pageBackground,
      );
      expect(
        AppTheme.lightTheme.extension<AppThemeDimensions>(),
        AppThemeDimensions.standard,
      );
      expect(
        AppTheme.darkTheme.extension<AppThemeDimensions>(),
        AppThemeDimensions.standard,
      );
      for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
        expectContrast(
          theme.colorScheme.onSurface,
          theme.colorScheme.surface,
          4.5,
        );
        expectContrast(
          theme.colorScheme.onSurfaceVariant,
          theme.colorScheme.surfaceContainerHigh,
          4.5,
        );
        expectContrast(
          theme.colorScheme.onPrimary,
          theme.colorScheme.primary,
          4.5,
        );
      }
    });
  });

  testWidgets('context extensions resolve Portuguese and English strings', (
    tester,
  ) async {
    Future<void> pumpLocalized(Locale locale) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Builder(
            builder: (context) => Scaffold(body: Text(context.l10n.actionSave)),
          ),
        ),
      );
    }

    await pumpLocalized(const Locale('pt', 'BR'));
    expect(find.text('Salvar'), findsOneWidget);

    await pumpLocalized(const Locale('en', 'US'));
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('context exposes semantic colors and respects text scaling', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            backgroundColor: context.colors.pageBackground,
            body: Text('Escala de fonte', style: context.textTheme.bodyLarge),
          ),
        ),
      ),
    );

    final textSize = tester.getSize(find.text('Escala de fonte'));
    expect(textSize.height, greaterThan(24));
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
      AppTheme.lightColors.pageBackground,
    );
  });
}

void expectContrast(Color foreground, Color background, double minimum) {
  final foregroundLuminance = foreground.computeLuminance();
  final backgroundLuminance = background.computeLuminance();
  final lighter = foregroundLuminance > backgroundLuminance
      ? foregroundLuminance
      : backgroundLuminance;
  final darker = foregroundLuminance > backgroundLuminance
      ? backgroundLuminance
      : foregroundLuminance;
  final ratio = (lighter + 0.05) / (darker + 0.05);

  expect(
    ratio,
    greaterThanOrEqualTo(minimum),
    reason:
        'Expected ${foreground.toARGB32().toRadixString(16)} on '
        '${background.toARGB32().toRadixString(16)} to reach $minimum:1, '
        'but was ${ratio.toStringAsFixed(2)}:1.',
  );
}
