# CLAUDE.md

Guidance for Claude Code when working in this Flutter project.

## Project Shape

- This is a Flutter app for a bilingual fishing forecast/map experience.
- App entry point: `lib/main.dart`.
- State management uses Riverpod providers in `lib/core/state/app_state.dart`.
- Theme configuration lives in `lib/core/theme.dart`.
- Domain models and mock data live in `lib/data/`.
- The fish forecast scoring logic lives in `lib/features/prediction/scoring_engine.dart`.
- The map-first UI lives in `lib/features/map/`.
- Localized app copy is currently hand-written in `lib/l10n/app_strings.dart` using `AppLocale.zh` and `AppLocale.en`.

## Commands

Run these from `bridgelink_fishing/`:

- `flutter pub get` after dependency changes or a fresh checkout.
- `flutter analyze` for static checks.
- `flutter test` for widget/unit tests.
- `flutter run -d chrome` for quick UI verification on web.

## Working Guidelines

- Prefer editing files under `lib/` and `test/`; avoid generated directories such as `.dart_tool/`, `build/`, `ios/Flutter/ephemeral/`, and generated plugin registrants.
- Keep the current mock-data architecture unless the task explicitly asks to integrate live APIs.
- Keep UI text bilingual by updating `AppStrings` when adding user-facing copy.
- When adding forecast behavior, keep scoring deterministic and covered with focused tests where practical.
- The app currently defaults to Chinese (`AppLocale.zh`) and has a VIP toggle that gates forecast details locally.
- For UI changes, run the app and inspect the changed flow in a browser before calling the work complete when the environment allows it.
