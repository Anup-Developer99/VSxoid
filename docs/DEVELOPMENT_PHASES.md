# VSxoid development phases

Each phase should deliver a testable increment. A feature must not be presented as implemented until its underlying behavior exists.

| Phase | Deliverable |
| --- | --- |
| 1. Foundation | Flutter app structure, design tokens, responsive navigation shell, workspace states, smoke test, Android CI build |
| 2. Files and projects | Android Storage Access Framework integration, project workspace model, file tree, create/rename/delete/import/export |
| 3. Editor | Editor engine evaluation, editable documents, tabs, syntax colors, selection, undo/redo |
| 4. Code intelligence | Search, language server integration where feasible, completion, diagnostics and Problems view |
| 5. Terminal | Android shell integration, PTY-backed sessions, terminal rendering, lifecycle and permissions |
| 6. Source control | Git status, diff, stage/unstage, commit, history and GitHub authentication |
| 7. Execution and debugging | Task runner, supported language runtimes, debug protocol integration and launch configurations |
| 8. Extensions | VSxoid extension manifest, install/update/disable lifecycle, language and theme packages |
| 9. Settings and hardening | Preferences, account settings, accessibility, performance, crash handling and security review |
| 10. Release | Device testing, regression suite, app signing configuration, release notes and APK/AAB workflow |

## Phase 1 acceptance criteria

- App starts in a dark VS Code-inspired theme.
- Small screens use bottom navigation; wide screens use an activity rail.
- Workspace changes animate without losing the selected section.
- All five primary workspaces have distinct, honest placeholder states.
- A widget smoke test verifies the initial workspace.
- GitHub Actions generates the Android platform scaffold, analyzes, tests and builds a release APK.

## Architecture direction

- Flutter/Dart owns the cross-platform UI and application state.
- Kotlin is reserved for Android platform integrations through platform channels or plugins.
- Native C++ is reserved for measured performance-critical components.
- Editor, terminal, file access, Git and extension host are separate modules.
- Android's app sandbox and storage permissions are respected; a full Linux environment is a separate optional integration, not an assumption about the Android shell.
