# Phase 2: tokens, light and dark themes, Windows preview app

Objective: PLAN.md Phase 2 with both themes, plus a Windows app to see the design as it changes. Branch `feat/phase-2-tokens-theme`; delivery `ask-on-risk`; runners: `flutter test` per package, `dart test` at the root (catalog), `flutter analyze` at the root.

## Specs

- **S1 Tokens.** New package `packages/dotar_tokens`, depending only on Flutter: every value PLAN.md §3 lists, named by role, not by hue (colors, type scale, spacing, radii, sizes, durations, curves, blur, shell geometry). Brand default "Rgb(24, 84, 156)" = `Color(0xFF18549C)`.
- **S2 Themes.** New package `packages/dotar_theme`: owns Plus Jakarta Sans and `OFL.txt` (moved from `dotar_menu`); `DotarTheme.light()` and `DotarTheme.dark()`, both taking the app's brand, default `0xFF18549C`, used as `colorScheme.primary` ("seguiria usando cada uno el propio,con el default de  Rgb(24, 84, 156)"). User: "definamos ahora los temas". Assumption: palettes derived with `ColorScheme.fromSeed` from the brand; the menu stays dark in both modes (PLAN non-goal: its look is unchanged).
- **S3 Fonts.** Text styles name `package: 'dotar_theme'`; the family is `packages/dotar_theme/PlusJakartaSans`; no app declares it.
- **S4 Menu on tokens.** `dotar_menu` reads every value from tokens/theme: no `Color(0x...)` or literal `Duration(...)` left. Original tests still pass (visual behavior unchanged); `fonts_test` and `long_labels_test` adapted to the new font path; a test asserting the menu uses the token values. Orb motion geometry may stay local until Phase 3 extracts it to `dotar_motion`.
- **S5 Catalog.** The integration catalog covers the theme's options; the catalog test also checks public static methods' parameters (`DotarTheme.light/dark`).
- **S6 Windows app.** "me gustaria tene una app de window con los cambios que se van haciendo para poder tener una idea del diseño": `example/` gets a committed `windows/` folder and shows tokens, both themes on sample Material components, a brand picker, and the menu, navigated through the menu itself. `flutter run -d windows` in `example/` works.
- **S7 Docs.** PLAN.md records decision 2 and the Windows app; README lists the new packages and how to run the preview.

## Tasks

| ID | Specs | Route | Status | Commit |
|---|---|---|---|---|
| T1 | S1 | inline | done (RED→GREEN, 7 tests) | 0e52ffc |
| T2 | S2, S3 | inline | done (RED→GREEN, 7 tests) | 69f2a5e |
| T3 | S4 | inline | done (38 menu tests; goldens identical) | 69f2a5e |
| T4 | S5 | inline | done (RED→GREEN) | de05c54 |
| T5 | S6 | inline | done (6 tests; built and driven on Windows) | b89521e |
| T6 | S7 | inline | done (structural readback) | this commit |

Route: all inline; units are sequential (T2-T5 depend on T1/T2), so no Writer trigger reason applies.

## Log

- L1 (2026-11-27, user): "definamos ahora los temas , me gustaria tene una app de window con los cambios que se van haciendo para poder tener una idea del diseño"
- L2 (2026-11-27, user, earlier turn): "seguiria usando cada uno el propio,con el default de  Rgb(24, 84, 156)"
- L3: Forecast ~900 authored lines (generated `windows/` excluded). Menu hardcoded values mapped from `dotar_menu.dart` and `dotar_menu_shell.dart`; note orb 1 alpha is 0.6 (PLAN said 0.45 for the violet orb, which is orb 2: correct).
- L4: T2+T3 share a commit: moving the fonts without the menu change leaves a broken commit. Theme tests: inside its own package the font family is bare `PlusJakartaSans`, so the manifest check matches with `endsWith`.
- L5: T3 evidence: source scan finds 9+2 `Color(0x`/`Duration(` hits at the base, 0 now; 35 original tests pass with only the font path changed; differential goldens of the open menu (switch off/on) rendered at the base commit and on the change are pixel-identical; mutating `selectedFill` 0.2→0.25 makes them differ by 4.28%, so the check is sensitive. `dotar_menu_shell_test.dart` is unformatted from the origin and left untouched.
- L6: Native assess per commit: 0e52ffc medium/under_budget; 69f2a5e medium/under_budget (assess needs `--untracked-scope=exclude` with the inventory hash, else it reports unassessable/high). Risk: none (font path change only affects the unreleased dotar_menu).
- L7: T5 evidence: preview tests failed first because one long pump leaves the shell's animation at its first tick; the tests now step the clock. A 4 px overflow in the theme role swatches and a zero-width swatch bug (caught on a real Windows capture, then pinned by a test) were fixed. The release build was launched and driven with real clicks: Tokens, menu open (light and dark), Temas light and dark captured; Plus Jakarta Sans renders.
- L8: Finding for the owner: with the brand `0xFF18549C` kept as `primary` in the dark theme, text-colored primary (TextButton "Más", OutlinedButton "Cancelar") on the dark surface has low contrast (~2.3:1, below WCAG 4.5:1). Follows the owner's decision; needs their call.
- L9: A fresh app depending on `dotar_menu` by git with `path:` (local file URL, ref b89521e) resolves `dotar_theme` and `dotar_tokens` from the same checkout and analyzes clean; the skill's catalog is present in that checkout (42 entries).
- L10: Final checks: flutter analyze clean; catalog 3, tokens 7, theme 7, menu 38, example 6 tests pass. Assess b89521e: medium/under_budget, no review due.
