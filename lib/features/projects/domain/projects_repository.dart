import 'project_overview.dart';

/// Reads the projects visible to the current local user.
abstract interface class ProjectsRepository {
  Future<List<ProjectOverview>> readProjects({required int userId});
}

/// The local session has not supplied an owner ID for a scoped read.
class ProjectsSessionUnavailable implements Exception {
  const ProjectsSessionUnavailable();
}

/// Stored references or required fields do not match the expected project data.
class ProjectsDataIntegrityFailure implements Exception {
  const ProjectsDataIntegrityFailure(this.message);

  final String message;
}
