import 'package:flutter/material.dart';

import '../models/workspace_section.dart';
import '../theme/app_theme.dart';

class ActivityRail extends StatelessWidget {
  const ActivityRail({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final WorkspaceSection selected;
  final ValueChanged<WorkspaceSection> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(right: BorderSide(color: AppTheme.border)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          for (final section in WorkspaceSection.values)
            _RailButton(
              section: section,
              isSelected: selected == section,
              onTap: () => onSelected(section),
            ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.only(bottom: 14),
            child: Icon(Icons.account_circle_outlined, color: AppTheme.muted),
          ),
        ],
      ),
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.section,
    required this.isSelected,
    required this.onTap,
  });

  final WorkspaceSection section;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: section.label,
      child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          height: 54,
          decoration: BoxDecoration(
            color: isSelected
                ? AppTheme.accent.withValues(alpha: 0.10)
                : Colors.transparent,
            border: Border(
              left: BorderSide(
                color: isSelected ? AppTheme.accent : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Icon(
            section.icon,
            color: isSelected ? AppTheme.accent : AppTheme.muted,
            size: 22,
          ),
        ),
      ),
    );
  }
}
