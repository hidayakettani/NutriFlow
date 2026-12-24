# NutriFlow

Personalized meal planning and nutrition management application targeting Android and Web.

## Status

Project initialization complete. Business logic, final UI, localization (Spanish UI), and cloud services will be added in subsequent phases.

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
- User-facing interface text will be in Spanish in later phases.

## Common Commands

```powershell
flutter analyze
flutter test
flutter run -d emulator-5554
flutter build web
```
