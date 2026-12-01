import 'package:flutter/material.dart';
import 'package:project_x/core/theme/build_context_extensions.dart';
import 'package:project_x/features/projects/domain/project_overview.dart';

class ProjectStatusBadge extends StatelessWidget {
  const ProjectStatusBadge({required this.status, super.key});

  final ProjectStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (label, icon, foreground, background) = switch (status) {
      ProjectStatus.open => (
        context.l10n.projectStatusOpen,
        Icons.play_arrow_rounded,
        colors.infoText,
        colors.infoBackground,
      ),
      ProjectStatus.completed => (
        context.l10n.projectStatusCompleted,
        Icons.check_rounded,
        colors.successText,
        colors.successBackground,
      ),
      ProjectStatus.contractRescinded => (
        context.l10n.projectStatusRescinded,
        Icons.block_outlined,
        colors.warningText,
        colors.warningBackground,
      ),
      ProjectStatus.unknown => (
        context.l10n.projectStatusUnknown,
        Icons.help_outline,
        colors.textSecondary,
        colors.surfaceRaised,
      ),
    };

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Container(
          constraints: BoxConstraints(
            minHeight: context.dimensions.statusBadgeMinHeight,
          ),
          padding: context.dimensions.badgePadding,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(context.dimensions.badgeRadius),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: context.dimensions.statusBadgeIconSize,
                color: foreground,
              ),
              SizedBox(width: context.dimensions.gapCompact),
              Flexible(
                child: Text(
                  label,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
