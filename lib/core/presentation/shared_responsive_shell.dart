import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:project_x/core/theme/build_context_extensions.dart';

@immutable
class SharedShellDestination {
  const SharedShellDestination({
    required this.label,
    required this.icon,
    this.selectedIcon,
  }) : assert(label != '');

  final String label;
  final IconData icon;
  final IconData? selectedIcon;
}

/// Responsive navigation shell that leaves route ownership with its caller.
class SharedResponsiveShell extends StatefulWidget {
  const SharedResponsiveShell({
    required this.title,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.body,
    this.actions = const [],
    super.key,
  }) : assert(destinations.length > 0),
       assert(
         selectedIndex == null ||
             (selectedIndex >= 0 && selectedIndex < destinations.length),
       );

  final Widget title;
  final List<SharedShellDestination> destinations;
  final int? selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;
  final List<Widget> actions;

  @override
  State<SharedResponsiveShell> createState() => _SharedResponsiveShellState();
}

class _SharedResponsiveShellState extends State<SharedResponsiveShell> {
  static const double _expandedNavigationBreakpoint = 1120;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool? _landscapeNavigationExpanded;
  bool? _wasPortrait;
  bool _modalDrawerOpen = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = MediaQuery.sizeOf(context);
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : viewport.width;
        final height = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : viewport.height;
        final isPortrait = height > width;
        final dimensions = context.dimensions;
        if (_wasPortrait == true && !isPortrait && _modalDrawerOpen) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _wasPortrait == false && _modalDrawerOpen) {
              _scaffoldKey.currentState?.closeDrawer();
            }
          });
        }
        _wasPortrait = isPortrait;
        final isExpanded =
            !isPortrait &&
            (_landscapeNavigationExpanded ??
                width >= _expandedNavigationBreakpoint);

        return Scaffold(
          key: _scaffoldKey,
          onDrawerChanged: (isOpen) => _modalDrawerOpen = isOpen,
          drawerEnableOpenDragGesture: isPortrait,
          appBar: AppBar(
            leading: IconButton(
              tooltip: _navigationButtonLabel(context, isPortrait, isExpanded),
              icon: Icon(
                isPortrait || !isExpanded ? Icons.menu : Icons.menu_open,
              ),
              onPressed: isPortrait
                  ? () => _scaffoldKey.currentState?.openDrawer()
                  : () => setState(() {
                      _landscapeNavigationExpanded = !isExpanded;
                    }),
            ),
            title: widget.title,
            actions: widget.actions,
          ),
          drawer: Drawer(
            width: math.min(width * 0.88, dimensions.navigationDrawerMaxWidth),
            child: SafeArea(child: _buildNavigationDrawer(isModal: true)),
          ),
          body: SafeArea(
            child: Row(
              children: [
                SizedBox(
                  width: isPortrait
                      ? 0
                      : isExpanded
                      ? dimensions.expandedNavigationWidth
                      : dimensions.compactNavigationWidth,
                  child: isPortrait
                      ? null
                      : isExpanded
                      ? _buildNavigationDrawer(isModal: false)
                      : _buildNavigationRail(),
                ),
                Expanded(child: widget.body),
              ],
            ),
          ),
        );
      },
    );
  }

  String _navigationButtonLabel(
    BuildContext context,
    bool isPortrait,
    bool isExpanded,
  ) {
    if (isPortrait) return context.l10n.navigationMenuOpen;
    return isExpanded
        ? context.l10n.navigationCollapse
        : context.l10n.navigationExpand;
  }

  NavigationDrawer _buildNavigationDrawer({required bool isModal}) {
    return NavigationDrawer(
      selectedIndex: widget.selectedIndex,
      onDestinationSelected: (index) {
        if (isModal) _scaffoldKey.currentState?.closeDrawer();
        widget.onDestinationSelected(index);
      },
      children: [
        for (final destination in widget.destinations)
          NavigationDrawerDestination(
            icon: Icon(destination.icon),
            selectedIcon: Icon(destination.selectedIcon ?? destination.icon),
            label: Text(destination.label),
          ),
      ],
    );
  }

  Widget _buildNavigationRail() {
    if (widget.destinations.length == 1) {
      final destination = widget.destinations.single;
      return Center(
        child: IconButton(
          tooltip: destination.label,
          isSelected: widget.selectedIndex == 0,
          icon: Icon(destination.icon),
          selectedIcon: Icon(destination.selectedIcon ?? destination.icon),
          onPressed: () => widget.onDestinationSelected(0),
        ),
      );
    }

    return NavigationRail(
      selectedIndex: widget.selectedIndex,
      labelType: NavigationRailLabelType.none,
      scrollable: true,
      onDestinationSelected: widget.onDestinationSelected,
      destinations: [
        for (final destination in widget.destinations)
          NavigationRailDestination(
            icon: Icon(destination.icon),
            selectedIcon: Icon(destination.selectedIcon ?? destination.icon),
            label: Text(destination.label),
          ),
      ],
    );
  }
}
