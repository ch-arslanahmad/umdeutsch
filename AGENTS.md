---
title: AGENTS.md
---

# AGENTS.md

- Sources of truth: read `DESIGN.md` for visual and interaction requirements, `ARCHITECTURE.md` for app behavior and boundaries, and use Figma for visual references.
- Before editing, inspect the relevant code and preserve unrelated work. Reuse shared widgets, components, and semantic tokens; avoid hardcoded styling, duplicated logic, premature abstractions, and unnecessary dependencies. Let the directory structure evolve naturally.
- Use relevant installed skills when applicable, including `karpathy-guidelines`, `figma-design-to-code`, Flutter/Dart architecture, widget and integration testing, localization, and German-learning skills such as `deutsch-loop`.
- When an approved design decision changes, update `DESIGN.md` first and implement it consistently. Update `ARCHITECTURE.md` only when an actual architectural decision changes.
- Keep `lib/l10n/app_en.arb` and `app_de.arb` aligned; run `flutter gen-l10n` after changes. Never edit generated localization Dart files manually.
- Add named, public top-level `@Preview` functions for each page in its screen file, and separate previews beside reusable widgets. Page previews show the full page; component previews show only that widget in a realistic constrained parent. Use distinct previews for meaningful states and languages, with the app theme/localizations. Run `flutter widget-preview start`; Linux app runs (`flutter run -d linux`) are for development only.
- Keep tests minimal and focused on the behavior currently being built; add the smallest useful widget or unit test before expanding test coverage. Verify responsive layouts in English and German. Format changed Dart files with `dart format <changed Dart files>`, run `flutter analyze` and relevant tests (`flutter test` or `flutter test test/path/to/file_test.dart`). Report skipped or blocked checks; never claim untested functionality works.
- Android is the supported target. Preserve tracked native configuration and bundled assets with their license notices. Build a release APK with `flutter build apk --release`.
