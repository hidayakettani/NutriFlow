# NutriFlow

NutriFlow is a Flutter meal-planning and guided-cooking application for Android and web, with a Spanish-language interface and an adaptive layout.

**[Open the web beta](https://hidayakettani.github.io/NutriFlow/)**

## Status

- **Web:** public beta deployed to GitHub Pages; the weekly dashboard renders with demonstration data.
- **Android:** installable debug preview built by GitHub Actions, not a Play Store release.
- The beta is still under development; live cross-device synchronization and full platform parity are not claimed here.

## Build and verification

[Latest main build](https://github.com/hidayakettani/NutriFlow/actions/workflows/nutriflow.yml?query=branch%3Amain) · [26 December 2026 build and deployment](https://github.com/hidayakettani/NutriFlow/actions/runs/51960274149)

In the linked 26 December run, Flutter analysis completed without issues and 56 automated tests passed before the web build and deployment. The Android preview build also succeeded. These are automated build/test results, not full manual acceptance tests on physical devices.

## Architecture

Feature-first Clean Architecture:

```text
lib/
  app/                # Root app widget and composition root
  core/               # Shared infrastructure (constants, theme, errors, utils, services)
  features/           # Feature modules (data, domain, presentation)
    authentication/
    batch_cooking/
    dashboard/
    meal_planner/
    nutrition/
    pantry/
    recommendations/
    recipes/
    settings/
    shopping_list/
  shared/             # Cross-feature widgets and models
  main.dart           # Application entry point
```

## Target Platforms

- Android (mobile)
- Web (desktop browsers)

## Conventions

- Source code, documentation, class names, and comments are written in English.
- User-facing interface text is in Spanish in the current beta.

## Local Development

### 1. Prepare the project

Open a terminal in the folder containing `pubspec.yaml`. Use the Flutter stable SDK version pinned in the [build workflow](.github/workflows/nutriflow.yml), currently **3.50.4**. The project requires Dart SDK `^3.14.4` in `pubspec.yaml`.

```bash
flutter --version
flutter pub get --enforce-lockfile
```

Using the committed lockfile keeps the dependency versions aligned with CI.

### 2. Run a local preview

For the web preview, with Chrome installed:

```bash
flutter run -d chrome
```

For Android, set up the [Android development toolchain](https://docs.flutter.dev/platform-integration/android/setup), then start an emulator or connect a device. List its ID:

```bash
flutter devices
```

Run `flutter run -d DEVICE_ID`, replacing `DEVICE_ID` with the ID shown for your device.

### 3. Verify and build

The same analysis and test commands used in CI are:

```bash
flutter analyze
flutter test --no-pub
```

For a release web build targeting GitHub Pages at `/NutriFlow/`:

```bash
flutter build web --release --no-pub --no-wasm-dry-run --base-href /NutriFlow/
```

The generated files are in `build/web/`. The base path is specific to the repository's Pages deployment; the local Chrome preview above does not need it.

The dependency install, analysis, test, web build and Android debug build steps succeeded in [CI run 52299550460](https://github.com/hidayakettani/NutriFlow/actions/runs/52299550460). The local preview instructions have not been independently rerun on a clean machine.
