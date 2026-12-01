# VSxoid

A mobile-first, VS Code-inspired IDE for Android, built with Flutter and Dart.

## Ten-phase roadmap

1. **Phase 1 — Foundation:** app structure, theme, responsive navigation, workspace shell and Android CI.
2. Phase 2 — File explorer and project management.
3. Phase 3 — Code editor and tabs.
4. Phase 4 — Search, language intelligence and diagnostics.
5. Phase 5 — Interactive Android terminal.
6. Phase 6 — Git and GitHub integration.
7. Phase 7 — Run/build tasks and debugging foundation.
8. Phase 8 — Extension architecture and language packages.
9. Phase 9 — Settings, account integration and hardening.
10. Phase 10 — Testing, release preparation and APK/AAB delivery.

See [docs/DEVELOPMENT_PHASES.md](docs/DEVELOPMENT_PHASES.md) for phase deliverables and acceptance criteria.

## Current status

Phases 1–3 are implemented in the current source:
- Responsive VS Code-inspired IDE shell and dark theme.
- Android folder picker, local project creation, nested explorer, file and folder creation.
- Multi-tab text editor, line numbers, editing, saving and unsaved-change prompts.

Search, advanced language intelligence, terminal, Git, extensions and debugging are later-phase work.

## Build on GitHub (recommended for phone-only development)

The **Android build** workflow runs on every push to `main` and can also be started manually:

1. Open the repository's **Actions** tab.
2. Select **Android build**.
3. Choose **Run workflow** if you want to trigger it manually.
4. Open the completed run and download the `VSxoid-android-apk` artifact.

The workflow creates the Android platform scaffold, sets Android `compileSdk` to API 36 for current AndroidX plugin requirements, runs `flutter analyze`, runs the widget tests, builds a release APK and uploads it as an artifact.

## Build locally

Requirements: Flutter stable and Android SDK.

For a fresh checkout, generate the Android platform files once:

```bash
flutter create --platforms=android --org com.anup --project-name vsxoid .
flutter pub get
flutter analyze
flutter test
flutter run
```

Build a release APK:

```bash
flutter build apk --release
```

APK output: `build/app/outputs/flutter-apk/app-release.apk`.

## License

MIT. See [LICENSE](LICENSE).
