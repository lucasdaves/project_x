import 'package:flutter/material.dart';
import 'package:project_x/core/presentation/shared_responsive_shell.dart';
import 'package:project_x/core/theme/build_context_extensions.dart';
import 'package:project_x/features/projects/domain/project_overview.dart';
import 'package:project_x/features/projects/presentation/project_detail_view.dart';
import 'package:project_x/features/projects/presentation/projects_list_view.dart';

/// Local preview container for project list/detail interactions.
/// Hosts can instead map these views to URLs through the app composition.
class ProjectsFeatureShell extends StatefulWidget {
  const ProjectsFeatureShell({required this.projects, super.key});

  final List<ProjectOverview> projects;

  @override
  State<ProjectsFeatureShell> createState() => _ProjectsFeatureShellState();
}

class _ProjectsFeatureShellState extends State<ProjectsFeatureShell> {
  ProjectOverview? _selectedProject;

  @override
  Widget build(BuildContext context) {
    final selectedProject = _selectedProject;
    return ProjectsPageFrame(
      onProjectsSelected: () => setState(() => _selectedProject = null),
      body: IndexedStack(
        index: selectedProject == null ? 0 : 1,
        children: [
          ProjectsListView(
            projects: widget.projects,
            onOpenProject: (project) {
              setState(() => _selectedProject = project);
            },
          ),
          if (selectedProject case final project?)
            ProjectDetailView(
              project: project,
              onBack: () => setState(() => _selectedProject = null),
            )
          else
            const SizedBox.shrink(),
        ],
      ),
    );
  }
}

/// Feature-specific frame shared by the local preview and router composition.
class ProjectsPageFrame extends StatelessWidget {
  const ProjectsPageFrame({
    required this.body,
    required this.onProjectsSelected,
    super.key,
  });

  final Widget body;
  final VoidCallback onProjectsSelected;

  @override
  Widget build(BuildContext context) {
    return SharedResponsiveShell(
      title: Text(context.l10n.appName),
      destinations: [
        SharedShellDestination(
          label: context.l10n.projectsTitle,
          icon: Icons.folder_outlined,
          selectedIcon: Icons.folder,
        ),
      ],
      selectedIndex: 0,
      onDestinationSelected: (_) => onProjectsSelected(),
      body: body,
    );
  }
}
