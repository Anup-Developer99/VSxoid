import 'package:flutter/material.dart';

import '../models/workspace_section.dart';
import '../theme/app_theme.dart';

class WorkspaceView extends StatelessWidget {
  const WorkspaceView({required this.section, super.key});

  final WorkspaceSection section;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _WorkspaceHeader(section: section),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _buildContent(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (section == WorkspaceSection.explorer) {
      return const _ExplorerHome();
    }

    return _ComingSoon(section: section);
  }
}

class _WorkspaceHeader extends StatelessWidget {
  const _WorkspaceHeader({required this.section});

  final WorkspaceSection section;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 17, 12, 15),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section.label.toUpperCase(),
                  style: const TextStyle(
                    color: AppTheme.muted,
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  section.subtitle,
                  style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: () {},
            icon: const Icon(Icons.refresh_rounded, size: 19),
          ),
          IconButton(
            tooltip: 'Collapse panel',
            onPressed: () {},
            icon: const Icon(Icons.vertical_align_top_rounded, size: 19),
          ),
        ],
      ),
    );
  }
}

class _ExplorerHome extends StatelessWidget {
  const _ExplorerHome();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF222E42), Color(0xFF20232B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.border),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.terminal_rounded, color: AppTheme.accent, size: 27),
              SizedBox(height: 14),
              Text(
                'Your workspace starts here.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: 6),
              Text(
                'VSxoid is being built as a mobile-first development environment. '
                'Open a project to begin working with your files.',
                style: TextStyle(
                  color: AppTheme.muted,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'GET STARTED',
          style: TextStyle(
            color: AppTheme.muted,
            fontSize: 11,
            letterSpacing: 1.1,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        const _ActionTile(
          icon: Icons.create_new_folder_outlined,
          title: 'Create a project',
          detail: 'Project creation arrives in Phase 2.',
        ),
        const SizedBox(height: 8),
        const _ActionTile(
          icon: Icons.folder_copy_outlined,
          title: 'Open a folder',
          detail: 'Local file access is being added in Phase 2.',
        ),
        const SizedBox(height: 8),
        const _ActionTile(
          icon: Icons.code_rounded,
          title: 'Open the editor',
          detail: 'The editing engine arrives in Phase 3.',
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.border),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, color: AppTheme.accent, size: 18),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Phase 1 foundation build · Features are enabled as each phase is completed.',
                  style: TextStyle(
                    color: AppTheme.muted,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.accent, size: 21),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: const TextStyle(color: AppTheme.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppTheme.muted, size: 18),
        ],
      ),
    );
  }
}

class _ComingSoon extends StatelessWidget {
  const _ComingSoon({required this.section});

  final WorkspaceSection section;

  @override
  Widget build(BuildContext context) {
    final phase = switch (section) {
      WorkspaceSection.search => 'Phase 4',
      WorkspaceSection.sourceControl => 'Phase 6',
      WorkspaceSection.extensions => 'Phase 8',
      WorkspaceSection.settings => 'Phase 9',
      WorkspaceSection.explorer => 'Phase 2',
    };

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(section.icon, size: 42, color: AppTheme.accent),
            const SizedBox(height: 15),
            Text(
              section.label,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'This workspace is scheduled for $phase. '
              'It will become functional in that development phase.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.muted,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
