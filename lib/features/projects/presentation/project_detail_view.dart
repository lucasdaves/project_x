import 'package:flutter/material.dart';
import 'package:project_x/core/theme/build_context_extensions.dart';
import 'package:project_x/features/projects/domain/project_overview.dart';
import 'package:project_x/features/projects/presentation/project_progress.dart';
import 'package:project_x/features/projects/presentation/project_status_badge.dart';

class ProjectDetailView extends StatelessWidget {
  const ProjectDetailView({
    required this.project,
    required this.onBack,
    super.key,
  });

  final ProjectOverview project;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final clientLabel = project.clientNames.isEmpty
        ? context.l10n.projectNoClients
        : project.clientNames
              .map((name) => name ?? context.l10n.projectClientNameUnavailable)
              .join(' · ');
    return SingleChildScrollView(
      padding: context.dimensions.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OutlinedButton.icon(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back),
            label: Text(context.l10n.projectBackToList),
          ),
          SizedBox(height: context.dimensions.gapSection),
          Text(
            context.l10n.projectDetailsTitle,
            style: context.textTheme.titleMedium?.copyWith(
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: context.dimensions.gapTight),
          Semantics(
            header: true,
            child: Text(
              project.name,
              style: context.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(height: context.dimensions.gapMedium),
          ProjectStatusBadge(status: project.status),
          SizedBox(height: context.dimensions.gapSection),
          _DetailPanel(
            title: context.l10n.projectOverviewHeading,
            children: [
              _DetailField(
                label: context.l10n.projectClientLabel,
                value: clientLabel,
              ),
              SizedBox(height: context.dimensions.gapLarge),
              _DetailField(
                label: context.l10n.projectDescriptionLabel,
                value: project.description ?? context.l10n.projectNoDescription,
              ),
            ],
          ),
          SizedBox(height: context.dimensions.gapLarge),
          _DetailPanel(
            title: context.l10n.projectStagesHeading,
            children: [
              ProjectProgress(project: project),
              SizedBox(height: context.dimensions.gapLarge),
              for (final stage in project.stages) ...[
                Divider(
                  height: context.dimensions.dividerHeight,
                  thickness: context.dimensions.dividerThickness,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: context.dimensions.stageVerticalPadding,
                  ),
                  child: _ProjectStageRow(stage: stage),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailPanel extends StatelessWidget {
  const _DetailPanel({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: context.colors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.dimensions.cardRadius),
        side: BorderSide(
          color: context.colors.outline,
          width: context.dimensions.outlineWidth,
        ),
      ),
      child: Padding(
        padding: context.dimensions.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: context.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: context.dimensions.gapLarge),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _DetailField extends StatelessWidget {
  const _DetailField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textTheme.labelLarge?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        SizedBox(height: context.dimensions.gapTight),
        Text(value, style: context.textTheme.bodyLarge),
      ],
    );
  }
}

class _ProjectStageRow extends StatelessWidget {
  const _ProjectStageRow({required this.stage});

  final ProjectStage stage;

  @override
  Widget build(BuildContext context) {
    final (icon, label, color) = switch (stage.status) {
      ProjectStageStatus.completed => (
        Icons.check_circle_outline,
        context.l10n.projectStageCompleted,
        context.colors.successText,
      ),
      ProjectStageStatus.inProgress => (
        Icons.radio_button_checked,
        context.l10n.projectStageInProgress,
        context.colors.infoText,
      ),
      ProjectStageStatus.pending => (
        Icons.radio_button_unchecked,
        context.l10n.projectStagePending,
        context.colors.textSecondary,
      ),
      ProjectStageStatus.unknown => (
        Icons.help_outline,
        context.l10n.projectStageUnknown,
        context.colors.textSecondary,
      ),
    };

    final dimensions = context.dimensions;
    return LayoutBuilder(
      builder: (context, constraints) => Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: dimensions.gapMedium,
        runSpacing: dimensions.gapTight,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: dimensions.mediumIconSize, color: color),
                SizedBox(width: dimensions.gapMedium),
                Flexible(child: Text(stage.name)),
              ],
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.end,
            style: context.textTheme.bodySmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
