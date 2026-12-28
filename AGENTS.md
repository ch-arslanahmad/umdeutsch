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
- Do not create test files or add tests unless the user explicitly requests them. Do not keep test files in the project unless the user explicitly requests them. Verify responsive layouts in English and German. Format changed Dart files with `dart format <changed Dart files>` and run `flutter analyze`. Run tests only when the user explicitly requests them.
- Android is the supported target. Preserve tracked native configuration and bundled assets with their license notices. Keep APKs as small as practical, aiming for 20–30 MB or smaller without treating 30 MB as a hard failure limit. Local hooks must not build APKs; CI may build split APKs and report their sizes.
