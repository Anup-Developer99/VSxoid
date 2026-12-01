import 'package:flutter/material.dart';

enum WorkspaceSection {
  explorer,
  search,
  sourceControl,
  extensions,
  settings,
}

extension WorkspaceSectionDetails on WorkspaceSection {
  String get label {
    switch (this) {
      case WorkspaceSection.explorer:
        return 'Explorer';
      case WorkspaceSection.search:
        return 'Search';
      case WorkspaceSection.sourceControl:
        return 'Source Control';
      case WorkspaceSection.extensions:
        return 'Extensions';
      case WorkspaceSection.settings:
        return 'Settings';
    }
  }

  IconData get icon {
    switch (this) {
      case WorkspaceSection.explorer:
        return Icons.folder_open_outlined;
      case WorkspaceSection.search:
        return Icons.search;
      case WorkspaceSection.sourceControl:
        return Icons.account_tree_outlined;
      case WorkspaceSection.extensions:
        return Icons.extension_outlined;
      case WorkspaceSection.settings:
        return Icons.settings_outlined;
    }
  }

  String get subtitle {
    switch (this) {
      case WorkspaceSection.explorer:
        return 'Your projects and files';
      case WorkspaceSection.search:
        return 'Find text across your workspace';
      case WorkspaceSection.sourceControl:
        return 'Git changes and repository history';
      case WorkspaceSection.extensions:
        return 'Add languages, themes and tools';
      case WorkspaceSection.settings:
        return 'Configure your IDE experience';
    }
  }
}
