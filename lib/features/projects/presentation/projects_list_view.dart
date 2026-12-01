import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:project_x/core/theme/build_context_extensions.dart';
import 'package:project_x/features/projects/domain/project_overview.dart';
import 'package:project_x/features/projects/presentation/project_progress.dart';
import 'package:project_x/features/projects/presentation/project_status_badge.dart';

class ProjectsListView extends StatefulWidget {
  const ProjectsListView({
    required this.projects,
    required this.onOpenProject,
    super.key,
  });

  final List<ProjectOverview> projects;
  final ValueChanged<ProjectOverview> onOpenProject;

  @override
  State<ProjectsListView> createState() => _ProjectsListViewState();
}

class _ProjectsListViewState extends State<ProjectsListView> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final normalizedQuery = _query.trim().toLowerCase();
    final filtered = widget.projects
        .where((project) {
          if (normalizedQuery.isEmpty) return true;
          return [
            project.name,
            project.clientNames.whereType<String>().join(' '),
            project.description ?? '',
          ].any((value) => value.toLowerCase().contains(normalizedQuery));
        })
        .toList(growable: false);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final dimensions = context.dimensions;
        final spacing = dimensions.gapLarge;
        final contentWidth = width - dimensions.pagePadding.horizontal;
        const minimumCardWidth = 320.0;
        final columns =
            ((contentWidth + spacing) / (minimumCardWidth + spacing))
                .floor()
                .clamp(1, 3);
        final cardWidth = math.max(
          0.0,
          (contentWidth - (columns - 1) * spacing) / columns,
        );

        return SingleChildScrollView(
          padding: dimensions.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  context.l10n.projectsTitle,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(height: dimensions.gapCompact),
              Text(
                context.l10n.projectsSubtitle,
                style: context.textTheme.bodyLarge?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
              SizedBox(height: dimensions.gapSection),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: TextField(
                  key: const ValueKey('projects-search-field'),
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: context.l10n.projectsSearch,
                    prefixIcon: const Icon(Icons.search),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              SizedBox(height: dimensions.gapSection),
              Text(
                context.l10n.projectsCount(filtered.length),
                style: context.textTheme.labelLarge?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
              SizedBox(height: dimensions.gapMedium),
              if (filtered.isEmpty)
                _EmptyProjectsState(hasQuery: normalizedQuery.isNotEmpty)
              else
                Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final project in filtered)
                      SizedBox(
                        width: cardWidth,
                        child: _ProjectCard(
                          project: project,
                          onTap: () => widget.onOpenProject(project),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({required this.project, required this.onTap});

  final ProjectOverview project;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final clientLabel = project.clientNames.isEmpty
        ? context.l10n.projectNoClients
        : project.clientNames
              .map((name) => name ?? context.l10n.projectClientNameUnavailable)
              .join(' · ');
    return Tooltip(
      message: context.l10n.projectOpenNamed(project.name),
      child: Card(
        key: ValueKey('project-card-${project.id}'),
        color: colors.surface,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.dimensions.cardRadius),
          side: BorderSide(
            color: colors.outline,
            width: context.dimensions.outlineWidth,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: context.dimensions.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: context.dimensions.gapMedium,
                  runSpacing: context.dimensions.gapSmall,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Icon(Icons.folder_outlined, color: colors.textSecondary),
                    ProjectStatusBadge(status: project.status),
                  ],
                ),
                SizedBox(height: context.dimensions.gapMedium),
                Text(
                  project.name,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: context.dimensions.gapSmall),
                Row(
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: context.dimensions.smallIconSize,
                      color: colors.textSecondary,
                    ),
                    SizedBox(width: context.dimensions.gapCompact),
                    Expanded(
                      child: Text(
                        clientLabel,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: context.dimensions.gapMedium),
                Text(
                  project.description ?? context.l10n.projectNoDescription,
                  style: context.textTheme.bodyMedium,
                ),
                SizedBox(height: context.dimensions.gapLarge),
                ProjectProgress(project: project),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyProjectsState extends StatelessWidget {
  const _EmptyProjectsState({required this.hasQuery});

  final bool hasQuery;

  @override
  Widget build(BuildContext context) {
    final message = hasQuery
        ? context.l10n.projectsNoSearchResults
        : context.l10n.projectsEmpty;
    return Container(
      width: double.infinity,
      padding: context.dimensions.emptyStatePadding,
      decoration: BoxDecoration(
        border: Border.all(
          color: context.colors.outline,
          width: context.dimensions.outlineWidth,
        ),
        borderRadius: BorderRadius.circular(context.dimensions.cardRadius),
      ),
      child: Text(
        message,
        style: context.textTheme.bodyLarge?.copyWith(
          color: context.colors.textSecondary,
        ),
      ),
    );
  }
}
