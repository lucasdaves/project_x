import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:project_x/core/theme/app_theme.dart';
import 'package:project_x/core/theme/build_context_extensions.dart';
import 'package:project_x/features/projects/data/legacy_projects_repository.dart';
import 'package:project_x/features/projects/domain/project_overview.dart';
import 'package:project_x/features/projects/domain/projects_repository.dart';
import 'package:project_x/features/projects/presentation/project_detail_view.dart';
import 'package:project_x/features/projects/presentation/projects_feature_shell.dart';
import 'package:project_x/features/projects/presentation/projects_list_view.dart';
import 'package:project_x/l10n/app_localizations.dart';
import 'package:project_x/services/database/database_files.dart';

/// Observable session seam for the isolated projects composition.
///
/// It defaults to signed out. Hosts should update it only from a
/// generation-safe authentication/session source.
final projectsSessionUserIdProvider =
    NotifierProvider<ProjectsSessionUserIdNotifier, int?>(
      ProjectsSessionUserIdNotifier.new,
    );

/// Mutable session seam used by hosts that can provide an ordered identity.
class ProjectsSessionUserIdNotifier extends Notifier<int?> {
  ProjectsSessionUserIdNotifier([this._initialUserId]);

  final int? _initialUserId;

  @override
  int? build() => _initialUserId;

  /// Publishes a confirmed user ID, or `null` for pending/failed/signed-out.
  void updateSession(int? userId) => state = userId;
}

/// Reads the current user's projects through the legacy SQLite schema.
final projectsRepositoryProvider = Provider<ProjectsRepository>(
  (ref) => LegacyProjectsRepository(
    databaseProvider: () async => DatabaseService.instance.getDatabase(),
  ),
);

/// Keeps failures distinct from a successful empty project list.
final projectOverviewsProvider =
    FutureProvider.autoDispose<List<ProjectOverview>>((ref) {
      final userId = ref.watch(projectsSessionUserIdProvider);
      if (userId == null) throw const ProjectsSessionUnavailable();
      return ref.watch(projectsRepositoryProvider).readProjects(userId: userId);
    });

/// Stable router instance for the projects feature route tree.
final projectsRouterProvider = Provider<GoRouter>((ref) {
  final router = createProjectsRouter();
  ref.onDispose(router.dispose);
  return router;
});

GoRouter createProjectsRouter({String initialLocation = '/projects'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      ShellRoute(
        builder: (context, state, child) => ProjectsPageFrame(
          body: child,
          onProjectsSelected: () => context.go('/projects'),
        ),
        routes: [
          GoRoute(
            path: '/projects',
            builder: (context, state) => const _ProjectsListRoute(),
            routes: [
              GoRoute(
                path: ':projectId',
                builder: (context, state) => _ProjectDetailRoute(
                  projectId: state.pathParameters['projectId']!,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: _ProjectsRouteError(
        title: context.l10n.routeNotFoundTitle,
        message: context.l10n.routeNotFoundMessage,
      ),
    ),
  );
}

/// Isolated Riverpod + GoRouter host for the projects feature.
///
/// The legacy [MyApp] bootstrap and local session are intentionally not wrapped
/// or replaced by this composition. Hosts can inject another repository for a
/// different storage implementation or for tests. [parentContainer] is an
/// advanced host/test seam: it owns the repository, session and router
/// providers. When supplied, do not also pass [repository] or
/// [sessionUserId], and configure a non-default initial location on the
/// parent container's router provider.
class ProjectsRouterApp extends StatelessWidget {
  const ProjectsRouterApp({
    this.repository,
    this.sessionUserId,
    this.parentContainer,
    this.initialLocation = '/projects',
    this.locale,
    super.key,
  }) : assert(
         parentContainer == null || repository == null,
         'When parentContainer is set, provide the repository through it.',
       ),
       assert(
         parentContainer == null || sessionUserId == null,
         'When parentContainer is set, provide the session through it.',
       ),
       assert(
         parentContainer == null || initialLocation == '/projects',
         'When parentContainer is set, configure the router in that container.',
       );

  final ProjectsRepository? repository;
  final int? sessionUserId;
  final ProviderContainer? parentContainer;
  final String initialLocation;
  final Locale? locale;

  @override
  Widget build(BuildContext context) {
    final repository = this.repository;
    final sessionUserId = this.sessionUserId;
    final app = _ProjectsRouterMaterialApp(locale: locale);
    final parentContainer = this.parentContainer;
    if (parentContainer != null) {
      return UncontrolledProviderScope(container: parentContainer, child: app);
    }
    return ProviderScope(
      overrides: [
        if (repository != null)
          projectsRepositoryProvider.overrideWith((ref) => repository),
        if (sessionUserId != null)
          projectsSessionUserIdProvider.overrideWith(
            () => ProjectsSessionUserIdNotifier(sessionUserId),
          ),
        projectsRouterProvider.overrideWith((ref) {
          final router = createProjectsRouter(initialLocation: initialLocation);
          ref.onDispose(router.dispose);
          return router;
        }),
      ],
      child: _ProjectsRouterMaterialApp(locale: locale),
    );
  }
}

class _ProjectsRouterMaterialApp extends ConsumerWidget {
  const _ProjectsRouterMaterialApp({required this.locale});

  final Locale? locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Project X',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(projectsRouterProvider),
      debugShowCheckedModeBanner: false,
    );
  }
}

class _ProjectsListRoute extends ConsumerWidget {
  const _ProjectsListRoute();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectOverviewsProvider);
    return projects.when(
      skipLoadingOnRefresh: false,
      skipError: false,
      loading: () => Center(
        child: CircularProgressIndicator(
          semanticsLabel: context.l10n.projectsLoading,
        ),
      ),
      error: (_, __) => _ProjectsLoadFailure(
        onRetry: () => ref.invalidate(projectOverviewsProvider),
      ),
      data: (items) => ProjectsListView(
        projects: items,
        onOpenProject: (project) =>
            context.push('/projects/${Uri.encodeComponent(project.id)}'),
      ),
    );
  }
}

class _ProjectDetailRoute extends ConsumerWidget {
  const _ProjectDetailRoute({required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projects = ref.watch(projectOverviewsProvider);
    return projects.when(
      skipLoadingOnRefresh: false,
      skipError: false,
      loading: () => Center(
        child: CircularProgressIndicator(
          semanticsLabel: context.l10n.projectsLoading,
        ),
      ),
      error: (_, __) => _ProjectsLoadFailure(
        onRetry: () => ref.invalidate(projectOverviewsProvider),
      ),
      data: (items) {
        ProjectOverview? project;
        for (final candidate in items) {
          if (candidate.id == projectId) {
            project = candidate;
            break;
          }
        }
        if (project == null) {
          return _ProjectsRouteError(
            title: context.l10n.projectNotFoundTitle,
            message: context.l10n.routeNotFoundMessage,
          );
        }

        return ProjectDetailView(
          project: project,
          onBack: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/projects');
            }
          },
        );
      },
    );
  }
}

class _ProjectsLoadFailure extends StatelessWidget {
  const _ProjectsLoadFailure({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: context.dimensions.pagePadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.l10n.projectsLoadError,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyLarge,
            ),
            SizedBox(height: context.dimensions.gapMedium),
            OutlinedButton(
              onPressed: onRetry,
              child: Text(context.l10n.projectsRetry),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectsRouteError extends StatelessWidget {
  const _ProjectsRouteError({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: context.dimensions.pagePadding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.textTheme.headlineSmall,
            ),
            SizedBox(height: context.dimensions.gapSmall),
            Text(message, textAlign: TextAlign.center),
            SizedBox(height: context.dimensions.gapLarge),
            OutlinedButton(
              onPressed: () => context.go('/projects'),
              child: Text(context.l10n.projectBackToList),
            ),
          ],
        ),
      ),
    );
  }
}
