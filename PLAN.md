# dotar_design_flutter: migration plan

Dotar Soluciones' design system for Flutter: one repository, several packages, so every company app shares the same look, the same API and the same signature animations. The `_flutter` suffix names the technology at repository level; future siblings (`dotar_design_web`, `dotar_design_dotnet`, ...) follow the same pattern.

This document is the starting brief for the agent working in this repository. Read it fully before writing anything.

## 1. Origin

Everything starts from the existing package **`dotar_flutter_menu`**:

- Local path: `D:\DESARROLLO\ANTIGRAVITY\dotar_flutter_menu`
- Repository: https://github.com/alejandrop1105/dotar_flutter_menu (public, MIT)
- Last released tag: `v0.2.2`; source commit for this migration: `6cbe95b` on `main`
- Reference for its look and motion: DEAM-Resto's menu (`frontendV2`, `HomeShell`, `AnimatedDrawerContent`)

What it contains today:

| File | Lines | Content |
|---|---|---|
| `lib/dotar_flutter_menu.dart` | — | Barrel exporting the three files below |
| `lib/src/dotar_menu.dart` | 619 | `DotarMenu`, `DotarMenuUser`, `DotarMenuEntry` (sealed), `DotarMenuItem`, `DotarMenuSection`, `DotarMenuModeSwitch`; animated background (gradient + orbs + blur), signature "por Dotar Soluciones SAS" linking to the company site |
| `lib/src/dotar_menu_controller.dart` | 60 | `DotarMenuController` (ChangeNotifier), `DotarMenuScope` (InheritedNotifier) |
| `lib/src/dotar_menu_shell.dart` | 203 | `DotarMenuShell`: slides, lifts, scales and tilts the app to uncover the menu |
| `test/*.dart` | 1063 | `dotar_menu_test`, `dotar_menu_shell_test`, `fonts_test`, `long_labels_test` |
| `example/lib/main.dart` | 139 | Demo app |
| `fonts/` | — | Plus Jakarta Sans Regular/Medium/SemiBold/Bold/ExtraBold + `OFL.txt` |
| `docs/INTEGRATION.md` | — | Step-by-step integration into an existing app |

Constraints inherited from it: Dart SDK `^3.11.0`, Flutter `>=3.41.0`, only runtime dependency `url_launcher`, consumed as a **git dependency** (not on pub.dev, `publish_to: none`), `flutter pub get` needs no GitHub credentials (CI and Docker included).

**The old repository is not modified.** Apps pinned to `ref: v0.2.2` keep working and migrate when they choose.

## 2. Target structure

One repository, Dart **pub workspaces** (root `pubspec.yaml` with `workspace:`, each package with `resolution: workspace`). Dependencies flow in one direction only, top to bottom:

```
dotar_design_flutter/
├─ pubspec.yaml                 workspace root (not a package consumers use)
├─ packages/
│  ├─ dotar_tokens/             pure values: colors, typography scale, spacing, radii, durations, curves
│  ├─ dotar_theme/              ThemeData (dark, later light) built from tokens; bundles Plus Jakarta Sans
│  ├─ dotar_motion/             signature animations (animated gradient, orbs, blur backdrop, transitions)
│  ├─ dotar_widgets/            shared widgets (buttons, cards, inputs, dialogs, snackbars) — grows on demand
│  ├─ dotar_menu/               the migrated side menu, now built on theme + motion
│  └─ dotar_ui/                 umbrella: re-exports all of the above with one import
├─ example/                     catalog app showing every package
└─ docs/
```

Rules:

- `dotar_tokens` depends on nothing but Flutter. Nothing hardcodes a brand color, size or duration outside it.
- `dotar_menu` must not depend on `dotar_widgets` unless a widget is genuinely shared.
- Package names keep the `dotar_` prefix without `_flutter`: pub names never collide with npm or NuGet.
- **Versioning in lockstep:** one version for the whole repository, one tag (`v0.3.0`, ...), one `CHANGELOG.md`. The first release continues the old numbering at `v0.3.0`.
- Consumers depend through git with `path:`:

```yaml
dependencies:
  dotar_ui:
    git:
      url: https://github.com/alejandrop1105/dotar_design_flutter.git
      path: packages/dotar_ui
      ref: v0.3.0
```

## 3. Tokens to extract (where each one lives today)

Every value below is currently hardcoded in the menu. Each becomes a named token, and the menu reads it from there.

**Colors**

| Value | Today used for | Location |
|---|---|---|
| `0xFF1E1E2C` | Menu background, gradient base, blur overlay (α 0.15), shell `backgroundColor` default | `dotar_menu.dart:222,224,245`; `dotar_menu_shell.dart:26` |
| `0xFF4A2010` | Gradient warm stop | `dotar_menu.dart:223` |
| `0xFF102030` | Gradient cool stop | `dotar_menu.dart:225` |
| `0xFF6C3BDB` | Violet orb (α 0.45 → 0) | `dotar_menu.dart:447-448` |
| `Colors.redAccent` α 0.7 | Logout (danger) | `dotar_menu.dart:278,286` |
| `Colors.amber` | Dark-mode switch accent | `dotar_menu.dart:589,609-610` |
| `white`, `white70`, `white54`, `white38`, `white24` | Text/icon emphasis levels on dark | `dotar_menu.dart:319-612` |
| `grey.shade800` | Avatar placeholder | `dotar_menu.dart:359` |
| brand = `Theme.colorScheme.primary`; brandLight = lerp(brand, white, 0.2) | Orbs, selected item | `dotar_menu.dart:195-197` |

**Typography:** family `PlusJakartaSans`, weights 400/500/600/700/800, bundled with `package:` so apps declare no font (`dotar_menu.dart:14-25`, `pubspec.yaml`). Sizes in use: 10, 12 and the item/user sizes in `dotar_menu.dart`.

**Motion:** menu open/close 300 ms `Curves.easeInOut` (`dotar_menu_shell.dart:19-20`); background loop 3 s repeating (`dotar_menu.dart:178`); selection/switch 300 ms (`dotar_menu.dart:581`); backdrop blur sigma 25 (`dotar_menu.dart:243`).

**Shape:** radius 12 (selected item, `dotar_menu.dart:554`), radius 30 (open app, `dotar_menu_shell.dart` `borderRadius`).

**Shell geometry** (stays as `DotarMenuShell` parameters, defaults come from tokens): slide 250, lift 30, scale 0.85, rotation 0.1745 rad (~10°).

**Signature:** text "por Dotar Soluciones SAS" + app version, link `http://dotarsoluciones.com.ar` (`dotar_menu.dart:10`). Moves to `dotar_motion` or `dotar_widgets` as a reusable `DotarSignature` widget.

## 4. Phases

Each phase ends with tests green and the example app running. Commit per phase with Conventional Commits.

### Phase 1: scaffold and move the menu as-is
- `git init`, MIT `LICENSE`, `README.md`, `.gitignore`, `analysis_options.yaml` (`flutter_lints`), workspace root `pubspec.yaml`.
- Copy `lib/`, `test/`, `fonts/`, `example/` and `docs/INTEGRATION.md` from the origin into `packages/dotar_menu/` and `example/`. Record the source commit `6cbe95b` in the commit message.
- Rename the package to `dotar_menu`, the barrel to `lib/dotar_menu.dart`, and the font `package:` reference to match.
- **Acceptance:** all 4 original test files pass unchanged except for imports; public API identical (`DotarMenuShell`, `DotarMenu`, `DotarMenuController`, `DotarMenuScope`, `DotarMenuItem`, `DotarMenuSection`, `DotarMenuModeSwitch`, `DotarMenuUser`); example app runs.

### Phase 2: tokens and theme
- Create `dotar_tokens` with the values in section 3, named by role (e.g. `surfaceDeep`, `danger`, `onDarkMuted`), not by hue.
- Create `dotar_theme`: move the fonts and `OFL.txt` here; expose `DotarTheme.dark()`; text styles use `package: 'dotar_theme'`.
- Make `dotar_menu` read every value from tokens/theme. No `Color(0x...)` or literal `Duration(...)` left in `dotar_menu`.
- **Acceptance:** original tests still pass (visual behavior unchanged); `fonts_test` adapted to the new package path; a test asserting the menu uses the token values.

### Phase 3: motion
- Extract the animated gradient + orbs + blur from `_DotarMenuState` into `dotar_motion` as a reusable widget (e.g. `DotarAnimatedBackdrop`) taking brand colors and an optional controller.
- Extract `DotarSignature`.
- The menu composes them; its output is unchanged.
- **Acceptance:** menu tests pass; widget tests for the backdrop (disposes its controller, honors `MediaQuery.disableAnimations`) and the signature (opens the URL; reuse the fake launcher from `dotar_menu_test`).

### Phase 4: umbrella, catalog, release
- `dotar_ui` re-exports every package.
- `example/` becomes a catalog with one page per package. Started in Phase 2 as a Windows preview app (committed `windows/`; Tokens, Temas and Menú pages); each phase adds the pages for what it builds.
- `docs/INTEGRATION.md` rewritten for `dotar_ui`, plus a section **Migrating from dotar_flutter_menu** (dependency swap, import swap `package:dotar_flutter_menu/dotar_flutter_menu.dart` → `package:dotar_ui/dotar_ui.dart`, font path change `packages/dotar_flutter_menu/PlusJakartaSans` → `packages/dotar_theme/PlusJakartaSans`).
- `CHANGELOG.md`, tag `v0.3.0`.
- **Acceptance:** a fresh app depending only on `dotar_ui` via git with `path:` resolves without credentials and renders the menu.

### Phase 5: widgets (on demand only)
Add shared widgets to `dotar_widgets` only when a real app needs them, extracted from that app, not speculatively.
Started 2026-11-27 with `DotarBottomBar`, at the owner's request: the `curved` layout of DEAM-Resto (ported from the BSD-2 `curved_labeled_navigation_bar` it used) and the `pill` layout of InvoiceLens. The integration catalog asks which layout an app uses.

## 5. Open decisions (ask the owner before the phase that needs them)

1. **Company brand color:** today the menu takes `brand` from each app's `colorScheme.primary`. Should the system define one fixed Dotar primary, or keep it per app? (Phase 2)
   **Decided (2026-11-27):** per app, with a default of `Rgb(24, 84, 156)` (`Color(0xFF18549C)`). The default lives in the tokens (`brandDefault`) and is the primary of `DotarTheme.dark()`; the menu keeps reading `colorScheme.primary`, so apps that pass their own color keep it and the menu's own behavior is unchanged.
2. **Light theme:** the menu is dark only; there are no light tokens yet. Define them now or later? (Phase 2)
   **Decided (2026-11-27):** now. `DotarTheme.light()` and `DotarTheme.dark()` derive their palettes from the app's brand with `ColorScheme.fromSeed` and keep the brand itself as `primary` in both. The menu stays dark in both modes (non-goal: its look is unchanged). The owner also asked for a Windows app to see the design as it changes: `example/` is that preview from Phase 2 on (see Phase 4).
3. **Old repository:** after `v0.3.0`, add a deprecation note in `dotar_flutter_menu`'s README pointing here? (Phase 4; it touches the other repo, so only on explicit approval.)

## 5b. Agent integration (decided 2026-11-27)

The owner wants the agent integrating these packages into an app to ask about every option of the component as it stands at that version, with a default configuration first and a customization round on request:

- `skills/dotar-design-integration/SKILL.md` activates on a `dotar_design*` dependency or this repository's git URL. Integration applies defaults without asking; saying "personalizar Dotar" starts the question round.
- The agent reads `references/catalog.md` from the checkout of the ref the app pins, so the questions match that version.
- `test/integration_catalog_test.dart` (run with `dart test` at the root) fails when a public constructor parameter of any package lacks a catalog entry, or an entry names a parameter that is gone. **Every phase that adds or removes a public parameter updates the catalog**, with its default, default integration and question.

## 6. Non-goals

- Publishing to pub.dev.
- Changing the menu's look or motion during the migration: phases 1-4 are refactors with identical output.
- Modifying `dotar_flutter_menu` or any consuming app.
- Sibling design systems for other technologies.
