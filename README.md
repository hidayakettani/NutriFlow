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

## Common Commands

```powershell
flutter analyze
flutter test
flutter run -d emulator-5554
flutter build web
```
