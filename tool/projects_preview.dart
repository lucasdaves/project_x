import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:project_x/core/theme/app_theme.dart';
import 'package:project_x/core/theme/build_context_extensions.dart';
import 'package:project_x/features/projects/domain/project_overview.dart';
import 'package:project_x/features/projects/presentation/projects_feature_shell.dart';
import 'package:project_x/l10n/app_localizations.dart';

void main() {
  if (kReleaseMode) {
    throw UnsupportedError(
      'The projects preview is development-only and cannot run in release mode.',
    );
  }
  runApp(const _ProjectsPreviewApp());
}

class _ProjectsPreviewApp extends StatelessWidget {
  const _ProjectsPreviewApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.darkTheme,
      locale: const Locale('pt', 'BR'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const _ProjectsPreviewPage(),
    );
  }
}

class _ProjectsPreviewPage extends StatelessWidget {
  const _ProjectsPreviewPage();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.pageBackground,
      child: SafeArea(
        child: Column(
          children: [
            ColoredBox(
              color: context.colors.infoBackground,
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: context.dimensions.demoNoticePadding,
                  child: Text(
                    context.l10n.projectDemoNotice,
                    style: context.textTheme.labelLarge?.copyWith(
                      color: context.colors.infoText,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
            const Expanded(
              child: ProjectsFeatureShell(projects: _sampleProjects),
            ),
          ],
        ),
      ),
    );
  }
}

// Fictional examples stay in this development-only entrypoint and are never
// referenced by MyApp or a production feature composition.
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
