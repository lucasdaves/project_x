/// Read-only project information prepared by a feature-level coordinator.
///
/// This model contains no persistence or Flutter dependencies. The development
/// preview supplies fictional instances from its isolated tool entrypoint.
class ProjectOverview {
  const ProjectOverview({
    required this.id,
    required this.name,
    required this.clientNames,
    required this.description,
    required this.status,
    required this.stages,
  });

  final String id;
  final String name;
  final List<String?> clientNames;
  final String? description;
  final ProjectStatus status;
  final List<ProjectStage> stages;

  int get completedStageCount => stages
      .where((stage) => stage.status == ProjectStageStatus.completed)
      .length;

  double? get progress {
    if (stages.any((stage) => stage.status == ProjectStageStatus.unknown)) {
      return null;
    }
    return stages.isEmpty ? 0 : completedStageCount / stages.length;
  }
}

enum ProjectStatus { open, completed, contractRescinded, unknown }

class ProjectStage {
  const ProjectStage({required this.name, required this.status});

  final String name;
  final ProjectStageStatus status;
}

enum ProjectStageStatus { pending, inProgress, completed, unknown }
