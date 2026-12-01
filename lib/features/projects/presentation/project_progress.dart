import 'package:flutter/material.dart';
import 'package:project_x/core/theme/build_context_extensions.dart';
import 'package:project_x/features/projects/domain/project_overview.dart';

class ProjectProgress extends StatelessWidget {
  const ProjectProgress({required this.project, super.key});

  final ProjectOverview project;

  @override
  Widget build(BuildContext context) {
    final progress = project.progress;
    if (project.stages.isEmpty) {
      return Text(
        context.l10n.projectStagesEmpty,
        style: context.textTheme.bodyMedium?.copyWith(
          color: context.colors.textSecondary,
        ),
      );
    }
    if (progress == null) {
      return Text(
        context.l10n.projectProgressUnavailable,
        style: context.textTheme.bodyMedium?.copyWith(
          color: context.colors.textSecondary,
        ),
      );
    }
    final percent = (progress * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.projectStagesProgress(
                  project.completedStageCount,
                  project.stages.length,
                ),
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
            Text('$percent%'),
          ],
        ),
        SizedBox(height: context.dimensions.gapSmall),
        ClipRRect(
          borderRadius: BorderRadius.circular(
            context.dimensions.progressRadius,
          ),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: context.dimensions.progressThickness,
            backgroundColor: context.colors.surfaceRaised,
            color: context.colors.primary,
            semanticsLabel: context.l10n.projectProgressSemantics(percent),
          ),
        ),
      ],
    );
  }
}
