import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_x/app/projects_router_app.dart';
import 'package:project_x/features/projects/domain/project_overview.dart';
import 'package:project_x/features/projects/domain/projects_repository.dart';

void main() {
  const project = ProjectOverview(
    id: 'project-aurora',
    name: 'Projeto Aurora',
    clientNames: ['Cliente Aurora'],
    description: 'Identidade visual para uma cafeteria.',
    status: ProjectStatus.open,
    stages: [
      ProjectStage(name: 'Aprovação', status: ProjectStageStatus.inProgress),
    ],
  );

  test('parent container cannot be combined with owned provider options', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      () => ProjectsRouterApp(
        parentContainer: container,
        repository: _StaticProjectsRepository(const []),
      ),
      throwsAssertionError,
    );
    expect(
      () => ProjectsRouterApp(parentContainer: container, sessionUserId: 7),
      throwsAssertionError,
    );
    expect(
      () => ProjectsRouterApp(
        parentContainer: container,
        initialLocation: '/projects/project-aurora',
      ),
      throwsAssertionError,
    );
  });

  testWidgets('opens a project when the browser starts on its URL', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProjectsRouterApp(
        sessionUserId: 7,
        repository: _StaticProjectsRepository([project]),
        initialLocation: '/projects/project-aurora',
        locale: Locale('pt', 'BR'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Etapas do projeto'), findsOneWidget);
    expect(find.text('Aprovação'), findsOneWidget);
  });

  testWidgets('shows a localized not-found page for an unknown URL', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProjectsRouterApp(
        sessionUserId: 7,
        repository: _StaticProjectsRepository([project]),
        initialLocation: '/unknown',
        locale: Locale('pt', 'BR'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Página não encontrada'), findsOneWidget);
  });

  testWidgets('localizes an unknown URL with the selected locale', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProjectsRouterApp(
        sessionUserId: 7,
        repository: _StaticProjectsRepository([project]),
        initialLocation: '/unknown',
        locale: Locale('en', 'US'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Page not found'), findsOneWidget);
  });

  testWidgets('shows not-found when a direct project URL has no matching id', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProjectsRouterApp(
        sessionUserId: 7,
        repository: _StaticProjectsRepository([project]),
        initialLocation: '/projects/missing-project',
        locale: Locale('pt', 'BR'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Projeto não encontrado'), findsOneWidget);
  });

  testWidgets('opening and returning from detail updates the route', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProjectsRouterApp(
        sessionUserId: 7,
        repository: _StaticProjectsRepository([project]),
        locale: Locale('pt', 'BR'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('projects-search-field')),
      'Aurora',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('project-card-project-aurora')));
    await tester.pumpAndSettle();
    expect(find.text('Etapas do projeto'), findsOneWidget);

    await tester.tap(find.text('Voltar à lista de projetos'));
    await tester.pumpAndSettle();
    final searchField = tester.widget<TextField>(
      find.byKey(const ValueKey('projects-search-field')),
    );
    expect(searchField.controller?.text, 'Aurora');
  });

  testWidgets('shows loading while repository read is pending', (tester) async {
    final result = Completer<List<ProjectOverview>>();
    await tester.pumpWidget(
      ProjectsRouterApp(
        sessionUserId: 7,
        repository: _FunctionProjectsRepository(() => result.future),
        locale: const Locale('pt', 'BR'),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    result.complete(const []);
    await tester.pumpAndSettle();
    expect(find.text('Não há projetos cadastrados.'), findsOneWidget);
  });

  testWidgets('keeps an empty result distinct from a repository failure', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProjectsRouterApp(
        sessionUserId: 7,
        repository: _StaticProjectsRepository([]),
        locale: Locale('pt', 'BR'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Não há projetos cadastrados.'), findsOneWidget);
    expect(find.text('Não foi possível carregar os projetos.'), findsNothing);
  });

  testWidgets('shows an error and retries the repository read', (tester) async {
    final repository = _RetryProjectsRepository(project);
    await tester.pumpWidget(
      ProjectsRouterApp(
        sessionUserId: 7,
        repository: repository,
        locale: const Locale('pt', 'BR'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Não foi possível carregar os projetos.'), findsOneWidget);
    expect(repository.readCount, 1);

    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(repository.readCount, 2);
    expect(
      find.byKey(const ValueKey('project-card-project-aurora')),
      findsOneWidget,
    );
  });

  testWidgets('keeps unavailable fields and unknown statuses explicit', (
    tester,
  ) async {
    const projectWithUnavailableData = ProjectOverview(
      id: 'project-unknown',
      name: 'Projeto com campos indisponíveis',
      clientNames: [null],
      description: null,
      status: ProjectStatus.unknown,
      stages: [
        ProjectStage(
          name: 'Etapa sem status conhecido',
          status: ProjectStageStatus.unknown,
        ),
      ],
    );

    await tester.pumpWidget(
      ProjectsRouterApp(
        sessionUserId: 7,
        repository: _StaticProjectsRepository([projectWithUnavailableData]),
        initialLocation: '/projects/project-unknown',
        locale: Locale('pt', 'BR'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Status desconhecido'), findsOneWidget);
    expect(find.text('Nome do cliente indisponível'), findsOneWidget);
    expect(find.text('Sem descrição informada'), findsOneWidget);
    expect(find.text('Status indisponível'), findsOneWidget);
    expect(find.textContaining('Progresso indisponível'), findsOneWidget);
  });

  testWidgets('hides the previous account from detail during refresh', (
    tester,
  ) async {
    final nextSessionReadStarted = Completer<void>();
    final nextSessionRead = Completer<List<ProjectOverview>>();
    final repository = _UserScopedRepository((userId) {
      if (userId == 1) return Future.value([project]);
      nextSessionReadStarted.complete();
      return nextSessionRead.future;
    });
    final container = ProviderContainer(
      overrides: [projectsRepositoryProvider.overrideWith((ref) => repository)],
    );
    addTearDown(container.dispose);
    container.read(projectsSessionUserIdProvider.notifier).updateSession(1);

    await tester.pumpWidget(
      ProjectsRouterApp(
        parentContainer: container,
        locale: const Locale('pt', 'BR'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Projeto Aurora'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('project-card-project-aurora')));
    await tester.pumpAndSettle();
    expect(find.text('Etapas do projeto'), findsOneWidget);

    container.read(projectsSessionUserIdProvider.notifier).updateSession(2);
    await tester.pump();
    expect(container.read(projectOverviewsProvider).isLoading, isTrue);
    await nextSessionReadStarted.future;
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Projeto Aurora'), findsNothing);
    expect(find.text('Etapas do projeto'), findsNothing);

    nextSessionRead.completeError(StateError('fictional session failure'));
    await tester.pumpAndSettle();
    expect(find.text('Não foi possível carregar os projetos.'), findsOneWidget);
    expect(find.text('Projeto Aurora'), findsNothing);
  });

  testWidgets('hides the previous account from the list during refresh', (
    tester,
  ) async {
    final nextSessionReadStarted = Completer<void>();
    final nextSessionRead = Completer<List<ProjectOverview>>();
    final repository = _UserScopedRepository((userId) {
      if (userId == 1) return Future.value([project]);
      nextSessionReadStarted.complete();
      return nextSessionRead.future;
    });
    final container = ProviderContainer(
      overrides: [projectsRepositoryProvider.overrideWith((ref) => repository)],
    );
    addTearDown(container.dispose);
    container.read(projectsSessionUserIdProvider.notifier).updateSession(1);

    await tester.pumpWidget(
      ProjectsRouterApp(
        parentContainer: container,
        locale: const Locale('pt', 'BR'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Projeto Aurora'), findsOneWidget);

    container.read(projectsSessionUserIdProvider.notifier).updateSession(2);
    await tester.pump();
    expect(container.read(projectOverviewsProvider).isLoading, isTrue);
    await nextSessionReadStarted.future;
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Projeto Aurora'), findsNothing);

    nextSessionRead.completeError(StateError('fictional session failure'));
    await tester.pumpAndSettle();
    expect(find.text('Não foi possível carregar os projetos.'), findsOneWidget);
    expect(find.text('Projeto Aurora'), findsNothing);
  });
}

class _StaticProjectsRepository implements ProjectsRepository {
  const _StaticProjectsRepository(this.projects);

  final List<ProjectOverview> projects;

  @override
  Future<List<ProjectOverview>> readProjects({required int userId}) async =>
      projects;
}

class _FunctionProjectsRepository implements ProjectsRepository {
  const _FunctionProjectsRepository(this.read);

  final Future<List<ProjectOverview>> Function() read;

  @override
  Future<List<ProjectOverview>> readProjects({required int userId}) => read();
}

class _UserScopedRepository implements ProjectsRepository {
  _UserScopedRepository(this.read);

  final Future<List<ProjectOverview>> Function(int userId) read;

  @override
  Future<List<ProjectOverview>> readProjects({required int userId}) =>
      read(userId);
}

class _RetryProjectsRepository implements ProjectsRepository {
  _RetryProjectsRepository(this.project);

  final ProjectOverview project;
  int readCount = 0;

  @override
  Future<List<ProjectOverview>> readProjects({required int userId}) {
    readCount++;
    if (readCount == 1) return Future.error(StateError('fictional failure'));
    return Future.value([project]);
  }
}
