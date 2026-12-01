import 'package:project_x/features/projects/domain/project_overview.dart';
import 'package:project_x/features/projects/domain/projects_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Read-only adapter for the current local SQLite schema.
///
/// It receives the database and current owner as dependencies so tests can use
/// an in-memory database and a fictional session without opening user data.
class LegacyProjectsRepository implements ProjectsRepository {
  const LegacyProjectsRepository({
    required Future<Database> Function() databaseProvider,
  }) : _databaseProvider = databaseProvider;

  final Future<Database> Function() _databaseProvider;

  @override
  Future<List<ProjectOverview>> readProjects({required int userId}) async {
    final database = await _databaseProvider();
    return database.transaction(
      (transaction) => _readProjectsForOwner(transaction, userId),
    );
  }

  Future<List<ProjectOverview>> _readProjectsForOwner(
    Transaction transaction,
    int userId,
  ) async {
    final projectRows = await transaction.query(
      'tb_project',
      columns: [
        'atr_id',
        'atr_name',
        'atr_description',
        'atr_status',
        'tb_workflow_atr_id',
      ],
      where: 'tb_user_atr_id = ?',
      whereArgs: [userId],
      orderBy: 'atr_id',
    );
    if (projectRows.isEmpty) return const [];

    final projects = projectRows.map(_projectFromRow).toList(growable: false);
    final projectIds = projects.map((project) => project.databaseId).toList();
    final workflowIds = projects
        .map((project) => project.workflowId)
        .whereType<int>()
        .toSet()
        .toList(growable: false);

    final associationRows = await _queryIds(
      transaction,
      table: 'tb_project_finance_client',
      column: 'tb_project_atr_id',
      ids: projectIds,
      ownerId: userId,
      columns: ['tb_project_atr_id', 'tb_client_atr_id'],
    );
    final clientIds = associationRows
        .map((row) => _optionalInt(row, 'tb_client_atr_id'))
        .whereType<int>()
        .toSet()
        .toList(growable: false);
    final clientRows = await _queryIds(
      transaction,
      table: 'tb_client',
      column: 'atr_id',
      ids: clientIds,
      ownerId: userId,
      columns: ['atr_id', 'tb_personal_atr_id'],
    );
    final personalIds = clientRows
        .map((row) => _optionalInt(row, 'tb_personal_atr_id'))
        .whereType<int>()
        .toSet()
        .toList(growable: false);
    final personalRows = await _queryIds(
      transaction,
      table: 'tb_personal',
      column: 'atr_id',
      ids: personalIds,
      columns: ['atr_id', 'atr_name'],
    );

    final workflowRows = await _queryIds(
      transaction,
      table: 'tb_workflow',
      column: 'atr_id',
      ids: workflowIds,
      ownerId: userId,
      columns: ['atr_id'],
    );
    final foundWorkflowIds = workflowRows.map((row) => row['atr_id']).toSet();
    for (final workflowId in workflowIds) {
      if (!foundWorkflowIds.contains(workflowId)) {
        throw const ProjectsDataIntegrityFailure(
          'A project references a workflow that is unavailable to its owner.',
        );
      }
    }

    final stepRows = await _queryIds(
      transaction,
      table: 'tb_step',
      column: 'tb_workflow_atr_id',
      ids: workflowIds,
      columns: ['atr_id', 'tb_workflow_atr_id'],
      orderBy: 'atr_id',
    );
    final stepIds = stepRows.map((row) => _requiredInt(row, 'atr_id')).toList();
    final substepRows = await _queryIds(
      transaction,
      table: 'tb_substep',
      column: 'tb_step_atr_id',
      ids: stepIds,
      columns: ['atr_id', 'tb_step_atr_id', 'atr_name', 'atr_status'],
      orderBy: 'atr_id',
    );

    final clientNameById = <int, String?>{};
    final personalNameById = <int, String?>{};
    for (final row in personalRows) {
      personalNameById[_requiredInt(row, 'atr_id')] = _optionalString(
        row,
        'atr_name',
      );
    }
    for (final row in clientRows) {
      final clientId = _requiredInt(row, 'atr_id');
      final personalId = row['tb_personal_atr_id'];
      clientNameById[clientId] = personalId is int
          ? personalNameById[personalId]
          : null;
    }

    final clientsByProjectId = <int, List<String?>>{};
    final clientIdsByProjectId = <int, Set<int>>{};
    for (final row in associationRows) {
      final projectId = row['tb_project_atr_id'];
      final clientId = _optionalInt(row, 'tb_client_atr_id');
      if (projectId is! int) {
        throw const ProjectsDataIntegrityFailure(
          'A project association has an invalid project reference.',
        );
      }
      if (clientId == null) continue;
      clientsByProjectId.putIfAbsent(projectId, () => []);
      final associatedClientIds = clientIdsByProjectId.putIfAbsent(
        projectId,
        () => <int>{},
      );
      if (associatedClientIds.add(clientId)) {
        clientsByProjectId[projectId]!.add(clientNameById[clientId]);
      }
    }

    final workflowIdByStepId = <int, int>{};
    for (final row in stepRows) {
      workflowIdByStepId[_requiredInt(row, 'atr_id')] = _requiredInt(
        row,
        'tb_workflow_atr_id',
      );
    }
    final stagesByWorkflowId = <int, List<ProjectStage>>{};
    for (final row in substepRows) {
      final stepId = _requiredInt(row, 'tb_step_atr_id');
      final workflowId = workflowIdByStepId[stepId];
      if (workflowId == null) {
        throw const ProjectsDataIntegrityFailure(
          'A workflow substep references an unavailable step.',
        );
      }
      stagesByWorkflowId
          .putIfAbsent(workflowId, () => [])
          .add(
            ProjectStage(
              name: _requiredString(row, 'atr_name'),
              status: _stageStatus(row['atr_status']),
            ),
          );
    }

    return projects
        .map((project) {
          return ProjectOverview(
            id: project.databaseId.toString(),
            name: project.name,
            clientNames: List.unmodifiable(
              clientsByProjectId[project.databaseId] ?? const <String?>[],
            ),
            description: project.description,
            status: project.status,
            stages: List.unmodifiable(
              project.workflowId == null
                  ? const <ProjectStage>[]
                  : stagesByWorkflowId[project.workflowId] ??
                        const <ProjectStage>[],
            ),
          );
        })
        .toList(growable: false);
  }

  Future<List<Map<String, Object?>>> _queryIds(
    DatabaseExecutor executor, {
    required String table,
    required String column,
    required List<int> ids,
    int? ownerId,
    required List<String> columns,
    String? orderBy,
  }) async {
    if (ids.isEmpty) return const [];

    const maximumIdsPerQuery = 900;
    final rows = <Map<String, Object?>>[];
    for (var offset = 0; offset < ids.length; offset += maximumIdsPerQuery) {
      final batch = ids.skip(offset).take(maximumIdsPerQuery).toList();
      final idPlaceholders = List.filled(batch.length, '?').join(', ');
      final ownerFilter = ownerId == null ? '' : ' AND tb_user_atr_id = ?';
      final whereArgs = <Object?>[...batch];
      if (ownerId != null) whereArgs.add(ownerId);

      rows.addAll(
        await executor.query(
          table,
          columns: columns,
          where: '$column IN ($idPlaceholders)$ownerFilter',
          whereArgs: whereArgs,
          orderBy: orderBy,
        ),
      );
    }
    return rows;
  }

  _ProjectRow _projectFromRow(Map<String, Object?> row) {
    final workflowId = row['tb_workflow_atr_id'];
    if (workflowId != null && workflowId is! int) {
      throw const ProjectsDataIntegrityFailure(
        'A project has an invalid workflow reference.',
      );
    }
    return _ProjectRow(
      databaseId: _requiredInt(row, 'atr_id'),
      name: _requiredString(row, 'atr_name'),
      description: _optionalString(row, 'atr_description'),
      status: _projectStatus(row['atr_status']),
      workflowId: workflowId as int?,
    );
  }

  int _requiredInt(Map<String, Object?> row, String field) {
    final value = row[field];
    if (value is! int) {
      throw ProjectsDataIntegrityFailure(
        'A project record has an invalid $field.',
      );
    }
    return value;
  }

  String _requiredString(Map<String, Object?> row, String field) {
    final value = row[field];
    if (value is! String) {
      throw ProjectsDataIntegrityFailure(
        'A project record has an invalid $field.',
      );
    }
    return value;
  }

  String? _optionalString(Map<String, Object?> row, String field) {
    final value = row[field];
    if (value != null && value is! String) {
      throw ProjectsDataIntegrityFailure(
        'A project record has an invalid $field.',
      );
    }
    return value as String?;
  }

  int? _optionalInt(Map<String, Object?> row, String field) {
    final value = row[field];
    if (value != null && value is! int) {
      throw ProjectsDataIntegrityFailure(
        'A project record has an invalid $field.',
      );
    }
    return value as int?;
  }

  ProjectStatus _projectStatus(Object? value) => switch (value) {
    0 => ProjectStatus.open,
    1 => ProjectStatus.completed,
    2 => ProjectStatus.contractRescinded,
    _ => ProjectStatus.unknown,
  };

  ProjectStageStatus _stageStatus(Object? value) => switch (value) {
    0 => ProjectStageStatus.pending,
    1 => ProjectStageStatus.inProgress,
    2 => ProjectStageStatus.completed,
    _ => ProjectStageStatus.unknown,
  };
}

class _ProjectRow {
  const _ProjectRow({
    required this.databaseId,
    required this.name,
    required this.description,
    required this.status,
    required this.workflowId,
  });

  final int databaseId;
  final String name;
  final String? description;
  final ProjectStatus status;
  final int? workflowId;
}
