import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_x/core/theme/app_theme.dart';
import 'package:project_x/core/theme/app_theme_dimensions.dart';
import 'package:project_x/core/theme/build_context_extensions.dart';
import 'package:project_x/features/projects/domain/project_overview.dart';
import 'package:project_x/features/projects/presentation/projects_feature_shell.dart';
import 'package:project_x/l10n/app_localizations.dart';

void main() {
  group('projects preview', () {
    testWidgets('renders localized project list and demo notice', (
      tester,
    ) async {
      _setViewport(tester, const Size(400, 850));
      await tester.pumpWidget(_testApp(locale: const Locale('pt', 'BR')));

      expect(find.text('Projetos'), findsOneWidget);
      expect(find.text('Identidade visual Aurora'), findsOneWidget);
      expect(
        find.text('Prévia de demonstração · conteúdo fictício'),
        findsOneWidget,
      );
      expect(find.byTooltip('Abrir navegação'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('renders project copy in English', (tester) async {
      _setViewport(tester, const Size(800, 600));
      await tester.pumpWidget(_testApp(locale: const Locale('en')));

      expect(find.text('Projects'), findsOneWidget);
      expect(find.text('Search projects'), findsOneWidget);
      expect(find.text('Demo preview · fictional content'), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
      expect(find.byTooltip('Projects'), findsOneWidget);
    });

    testWidgets('respects system text scaling on a narrow viewport', (
      tester,
    ) async {
      _setViewport(tester, const Size(360, 800));
      await tester.pumpWidget(
        _testApp(locale: const Locale('pt', 'BR'), textScale: 1.8),
      );

      expect(find.byKey(const ValueKey('project-card-aurora')), findsOneWidget);
      expect(tester.getSize(find.text('Projetos')).height, greaterThan(30));
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'portrait list, drawer, and detail work across themes/locales',
      (tester) async {
        final variants = [
          (
            AppTheme.lightTheme,
            const Locale('pt', 'BR'),
            'Abrir navegação',
            'Projetos',
            'Voltar à lista de projetos',
          ),
          (
            AppTheme.lightTheme,
            const Locale('en'),
            'Open navigation',
            'Projects',
            'Back to projects',
          ),
          (
            AppTheme.darkTheme,
            const Locale('pt', 'BR'),
            'Abrir navegação',
            'Projetos',
            'Voltar à lista de projetos',
          ),
          (
            AppTheme.darkTheme,
            const Locale('en'),
            'Open navigation',
            'Projects',
            'Back to projects',
          ),
        ];

        for (final (theme, locale, menuLabel, projectsLabel, backLabel)
            in variants) {
          _setViewport(tester, const Size(360, 800));
          await tester.pumpWidget(
            _testApp(locale: locale, theme: theme, textScale: 1.8),
          );

          expect(find.text(projectsLabel), findsOneWidget);
          expect(find.byType(NavigationBar), findsNothing);
          await tester.tap(find.byTooltip(menuLabel));
          await tester.pumpAndSettle();
          expect(find.byType(NavigationDrawer), findsOneWidget);
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
          expect(find.byType(NavigationDrawer), findsNothing);

          final auroraCard = find.byKey(const ValueKey('project-card-aurora'));
          await tester.ensureVisible(auroraCard);
          await tester.tap(auroraCard);
          await tester.pumpAndSettle();
          expect(find.text(backLabel), findsOneWidget);
          expect(find.text(projectsLabel), findsNothing);
          expect(tester.takeException(), isNull);
          await tester.tap(find.text(backLabel));
          await tester.pumpAndSettle();
        }
      },
    );

    testWidgets('search opens details and back preserves the filter', (
      tester,
    ) async {
      _setViewport(tester, const Size(400, 850));
      await tester.pumpWidget(_testApp(locale: const Locale('pt', 'BR')));

      await tester.enterText(
        find.byKey(const ValueKey('projects-search-field')),
        'Aurora',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('project-card-aurora')), findsOneWidget);
      expect(find.byKey(const ValueKey('project-card-clinica')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('project-card-aurora')));
      await tester.pumpAndSettle();
      expect(find.text('Detalhes do projeto'), findsOneWidget);
      expect(find.text('2 de 4 etapas concluídas'), findsOneWidget);
      expect(find.text('Voltar à lista de projetos'), findsOneWidget);

      await tester.tap(find.text('Voltar à lista de projetos'));
      await tester.pumpAndSettle();
      expect(find.text('Projetos'), findsOneWidget);
      expect(
        tester
            .widget<TextField>(
              find.byKey(const ValueKey('projects-search-field')),
            )
            .controller!
            .text,
        'Aurora',
      );
      expect(find.byKey(const ValueKey('project-card-clinica')), findsNothing);
    });

    testWidgets('dimension overrides reach list and detail views', (
      tester,
    ) async {
      _setViewport(tester, const Size(800, 850));
      final dimensions = AppThemeDimensions.standard.copyWith(
        pagePadding: const EdgeInsets.all(36),
        gapLarge: 32,
        cardRadius: 22,
        outlineWidth: 3,
        dividerHeight: 4,
        dividerThickness: 2,
      );
      await tester.pumpWidget(
        _testApp(locale: const Locale('pt', 'BR'), dimensions: dimensions),
      );

      expect(
        tester
            .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
            .padding,
        const EdgeInsets.all(36),
      );

      final auroraCard = find.byKey(const ValueKey('project-card-aurora'));
      final clinicCard = find.byKey(const ValueKey('project-card-clinica'));
      expect(
        tester.getTopLeft(clinicCard).dx - tester.getTopLeft(auroraCard).dx,
        tester.getSize(auroraCard).width + 32,
      );
      final listCardShape =
          tester.widget<Card>(auroraCard).shape! as RoundedRectangleBorder;
      expect(listCardShape.borderRadius, BorderRadius.circular(22));
      expect(listCardShape.side.width, 3);

      await tester.tap(auroraCard);
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<SingleChildScrollView>(find.byType(SingleChildScrollView))
            .padding,
        const EdgeInsets.all(36),
      );
      final detailCardShape =
          tester.widget<Card>(find.byType(Card).first).shape!
              as RoundedRectangleBorder;
      expect(detailCardShape.borderRadius, BorderRadius.circular(22));
      expect(detailCardShape.side.width, 3);
      expect(tester.widget<Divider>(find.byType(Divider).first).height, 4);
      expect(tester.widget<Divider>(find.byType(Divider).first).thickness, 2);
    });

    testWidgets('reflows cards on resize and retains an open project', (
      tester,
    ) async {
      _setViewport(tester, const Size(400, 850));
      await tester.pumpWidget(_testApp(locale: const Locale('pt', 'BR')));
      final auroraCard = find.byKey(const ValueKey('project-card-aurora'));
      final clinicCard = find.byKey(const ValueKey('project-card-clinica'));

      expect(
        tester.getTopLeft(auroraCard).dx,
        tester.getTopLeft(clinicCard).dx,
      );
      await tester.tap(auroraCard);
      await tester.pumpAndSettle();

      _setViewport(tester, const Size(1280, 800));
      await tester.pumpAndSettle();

      expect(find.text('Detalhes do projeto'), findsOneWidget);
      expect(find.text('Identidade visual Aurora'), findsOneWidget);
      expect(find.byType(NavigationDrawer), findsOneWidget);
      expect(find.byTooltip('Recolher navegação'), findsOneWidget);
    });

    testWidgets('uses available landscape width to choose card columns', (
      tester,
    ) async {
      _setViewport(tester, const Size(800, 600));
      await tester.pumpWidget(
        _testApp(locale: const Locale('pt', 'BR'), textScale: 1.8),
      );

      final aurora = tester.getTopLeft(
        find.byKey(const ValueKey('project-card-aurora')),
      );
      final clinic = tester.getTopLeft(
        find.byKey(const ValueKey('project-card-clinica')),
      );

      expect(clinic.dx, greaterThan(aurora.dx + 100));
      expect(tester.takeException(), isNull);
    });
  });
}

Widget _testApp({
  required Locale locale,
  double textScale = 1,
  ThemeData? theme,
  AppThemeDimensions? dimensions,
}) {
  final baseTheme = theme ?? AppTheme.darkTheme;
  return MaterialApp(
    theme: dimensions == null
        ? baseTheme
        : baseTheme.copyWith(
            extensions: [baseTheme.extension<AppThemeColors>()!, dimensions],
          ),
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: Builder(
      builder: (context) => Material(
        color: context.colors.pageBackground,
        child: Column(
          children: [
            ColoredBox(
              color: context.colors.infoBackground,
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(AppLocalizations.of(context).projectDemoNotice),
                ),
              ),
            ),
            Expanded(child: ProjectsFeatureShell(projects: _sampleProjects)),
          ],
        ),
      ),
    ),
  );
}

const _sampleProjects = [
  ProjectOverview(
    id: 'aurora',
    name: 'Identidade visual Aurora',
    clientNames: ['Aurora Estúdio (fictício)'],
    description: 'Identidade visual e materiais de comunicação para uma marca de café local.',
    status: ProjectStatus.open,
    stages: [
      ProjectStage(name: 'Briefing', status: ProjectStageStatus.completed),
      ProjectStage(name: 'Pesquisa', status: ProjectStageStatus.completed),
      ProjectStage(
        name: 'Conceito visual',
        status: ProjectStageStatus.inProgress,
      ),
      ProjectStage(name: 'Entrega', status: ProjectStageStatus.pending),
    ],
  ),
  ProjectOverview(
    id: 'clinica',
    name: 'Site da Clínica Horizonte',
    clientNames: ['Clínica Horizonte (fictícia)'],
    description: 'Estrutura e conteúdo de um site institucional.',
    status: ProjectStatus.completed,
    stages: [
      ProjectStage(name: 'Conteúdo', status: ProjectStageStatus.completed),
      ProjectStage(name: 'Implementação', status: ProjectStageStatus.completed),
    ],
  ),
  ProjectOverview(
    id: 'atelier',
    name: 'Catálogo do Ateliê Maré',
    clientNames: ['Ateliê Maré (fictício)'],
    description: 'Organização visual de produtos e coleções sazonais.',
    status: ProjectStatus.contractRescinded,
    stages: [
      ProjectStage(name: 'Levantamento', status: ProjectStageStatus.pending),
      ProjectStage(name: 'Proposta', status: ProjectStageStatus.pending),
      ProjectStage(name: 'Produção', status: ProjectStageStatus.pending),
    ],
  ),
];

void _setViewport(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
}
