import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_x/app/projects_router_app.dart';
import 'package:project_x/features/projects/domain/project_overview.dart';
import 'package:project_x/features/projects/domain/projects_repository.dart';

void main() {
  const userOneProject = ProjectOverview(
    id: 'user-one-project',
    name: 'Projeto da sessão um',
    clientNames: [],
    description: null,
    status: ProjectStatus.open,
    stages: [],
  );
  const userTwoProject = ProjectOverview(
    id: 'user-two-project',
    name: 'Projeto da sessão dois',
    clientNames: [],
    description: null,
    status: ProjectStatus.open,
    stages: [],
  );

  test(
    'a late result from the previous user cannot replace the new session',
    () async {
      final firstRead = Completer<List<ProjectOverview>>();
      final secondReadStarted = Completer<void>();
      final secondRead = Completer<List<ProjectOverview>>();
      final repository = _SessionRepository((userId) {
        if (userId == 1) return firstRead.future;
        secondReadStarted.complete();
        return secondRead.future;
      });
      final container = ProviderContainer(
        overrides: [
          projectsRepositoryProvider.overrideWith((ref) => repository),
        ],
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        projectOverviewsProvider,
        (_, __) {},
      );
      addTearDown(subscription.close);

      await _until(() => container.read(projectOverviewsProvider).hasError);
      expect(
        container.read(projectOverviewsProvider).error,
        isA<ProjectsSessionUnavailable>(),
      );
      container.read(projectsSessionUserIdProvider.notifier).updateSession(1);
      await _until(() => repository.userIds.length == 1);
      expect(repository.userIds, [1]);

      container.read(projectsSessionUserIdProvider.notifier).updateSession(2);
      await secondReadStarted.future;
      secondRead.complete([userTwoProject]);
      await expectLater(
        container.read(projectOverviewsProvider.future),
        completion([userTwoProject]),
      );

      firstRead.complete([userOneProject]);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(projectOverviewsProvider).requireValue, [
        userTwoProject,
      ]);
      expect(repository.userIds, [1, 2]);
    },
  );

  test(
    'pending or logout session discards late results and reports no session',
    () async {
      final inFlightRead = Completer<List<ProjectOverview>>();
      final repository = _SessionRepository((_) => inFlightRead.future);
      final container = ProviderContainer(
        overrides: [
          projectsRepositoryProvider.overrideWith((ref) => repository),
        ],
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        projectOverviewsProvider,
        (_, __) {},
      );
      addTearDown(subscription.close);

      container.read(projectsSessionUserIdProvider.notifier).updateSession(1);
      await _until(() => repository.userIds.isNotEmpty);
      container
          .read(projectsSessionUserIdProvider.notifier)
          .updateSession(null);

      await _until(() => container.read(projectOverviewsProvider).hasError);
      expect(
        container.read(projectOverviewsProvider).error,
        isA<ProjectsSessionUnavailable>(),
      );
      inFlightRead.complete([userOneProject]);
      await Future<void>.delayed(Duration.zero);

      final currentState = container.read(projectOverviewsProvider);
      expect(currentState.hasError, isTrue);
      expect(currentState.error, isA<ProjectsSessionUnavailable>());
      expect(repository.userIds, [1]);
    },
  );
}

Future<void> _until(bool Function() condition) async {
  for (var attempt = 0; attempt < 100 && !condition(); attempt++) {
    await Future<void>.delayed(Duration.zero);
  }
  expect(condition(), isTrue, reason: 'expected asynchronous read to start');
}

class _SessionRepository implements ProjectsRepository {
  _SessionRepository(this.read);

  final Future<List<ProjectOverview>> Function(int userId) read;
  final userIds = <int>[];

  @override
  Future<List<ProjectOverview>> readProjects({required int userId}) {
    userIds.add(userId);
    return read(userId);
  }
}
