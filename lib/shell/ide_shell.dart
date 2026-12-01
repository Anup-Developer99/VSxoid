import 'package:flutter/material.dart';

import '../models/workspace_section.dart';
import '../theme/app_theme.dart';
import '../widgets/activity_rail.dart';
import '../widgets/status_bar.dart';
import '../screens/workspace_view.dart';

class IdeShell extends StatefulWidget {
  const IdeShell({super.key});

  @override
  State<IdeShell> createState() => _IdeShellState();
}

class _IdeShellState extends State<IdeShell> {
  WorkspaceSection _section = WorkspaceSection.explorer;

  void _selectSection(WorkspaceSection section) {
    setState(() => _section = section);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: Row(
              children: [
                const Icon(Icons.code_rounded, color: AppTheme.accent, size: 22),
                const SizedBox(width: 9),
                const Text('VSxoid'),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceRaised,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: const Text(
                    'PREVIEW',
                    style: TextStyle(
                      fontSize: 9,
                      letterSpacing: 0.8,
                      color: AppTheme.muted,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Search',
                onPressed: () => _selectSection(WorkspaceSection.search),
                icon: const Icon(Icons.search_rounded),
              ),
              IconButton(
                tooltip: 'More options',
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('More actions arrive in a later phase.')),
                ),
                icon: const Icon(Icons.more_vert_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    if (isWide)
                      ActivityRail(
                        selected: _section,
                        onSelected: _selectSection,
                      ),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0.025, 0),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: WorkspaceView(
                          key: ValueKey(_section),
                          section: _section,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const StatusBar(),
            ],
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: WorkspaceSection.values.indexOf(_section),
                  onDestinationSelected: (index) {
                    _selectSection(WorkspaceSection.values[index]);
                  },
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.folder_open_outlined),
                      selectedIcon: Icon(Icons.folder_open),
                      label: 'Files',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.search),
                      label: 'Search',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.account_tree_outlined),
                      label: 'Git',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.extension_outlined),
                      label: 'Extensions',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.settings_outlined),
                      label: 'Settings',
                    ),
                  ],
                ),
        );
      },
    );
  }
}
