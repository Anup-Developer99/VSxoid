# VSxoid development phases

## Phase 1 — IDE foundation
- Flutter app entry, dark VS Code-inspired theme and responsive Android-first shell.
- Compact app bar, explorer surface, editor area, tabs strip and status bar.
- Consistent spacing, separators, typography and interaction feedback.

## Phase 2 — Project and file management
- Open a folder through Android's system folder picker.
- Create a local project in the app's VSxoidProjects directory.
- Create files and folders, browse nested folders, refresh the project tree.
- Sort directories before files and show file-type icons.

## Phase 3 — Editor and tabs
- Open text files in editor tabs and switch between open files.
- Edit files in a monospace editor with token coloring for common keywords, strings, comments and numbers, plus a synchronized line-number gutter.
- Save files, indicate unsaved changes, and prompt before closing dirty tabs.
- Show file path, encoding, language extension and cursor line in the status bar.

## Not included in Phases 1–3
Search across the workspace, syntax diagnostics/autocomplete, terminal, Git operations,
extension installation, language runtimes, debugging and APK execution. These belong to
later phases and are not represented as working features in this build.
