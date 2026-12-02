---
name: dotar-design-integration
description: "Trigger: integrá/usá el diseño Dotar, dotar_design* dependency/git url, personalizar Dotar, barra inferior curva o píldora, número animado o sumatoria al cambiar. Wire Dotar packages; customize by questions."
license: MIT
metadata:
  author: "alejandrop1105"
  version: "1.4"
---

## Activation Contract

Load this skill when, in a Flutter app:
- the user asks to use or integrate the Dotar design ("integrá el diseño Dotar", "usá el diseño Dotar", "integrate the Dotar design");
- a `pubspec.yaml` gains, has or upgrades a dependency named `dotar_design*` or whose git `url` contains `dotar_design` (packages `dotar_theme`, `dotar_menu`, `dotar_ui`, ...);
- the user asks to customize the Dotar design ("personalizar Dotar", "personalizar el menú", "customize dotar");
- the user asks for a bottom bar layout ("personalicemos el menú de abajo con el diseño curvo", "barra inferior como InvoiceLens", "bottom bar pill");
- the user asks that a number count to its new value when it changes ("que cuando cambie un valor numérico aparezca una sumatoria", "número animado", "como los totales de DEAM-Resto").

## Hard Rules

- The packages come only from `https://github.com/alejandrop1105/dotar_design_flutter.git`, public: `flutter pub get` needs no credentials. Add them as in `assets/dependency.yaml`: git `url`, `path: packages/<package>`, and one `ref` shared by every Dotar package (they version in lockstep).
- `ref` is a full commit SHA, never a tag or branch name: the commit of the newest `v*` tag (its peeled `refs/tags/vX.Y.Z^{}` line in `git ls-remote --tags <url>`), with a `# vX.Y.Z` comment; with no tag, the SHA of `refs/heads/main`. A tag name fails `pub get` when the app depends on `dotar_theme` or `dotar_tokens` directly: the packages reach each other by path, which pub pins to the commit, not the tag.
- Read the catalog of the version the app resolves, never from memory: in `.dart_tool/package_config.json`, take the `rootUri` of a package from the `dotar_design_flutter` checkout, go up to the checkout root, and read `skills/dotar-design-integration/references/catalog.md` there. Use this skill's `references/catalog.md` only when that file is missing, and say so.
- Configure only through the packages' public parameters. Never edit, copy or fork package code.
- Integration asks no questions: it applies each entry's **Default integration**. Only the customization round asks.
- In the customization round, skip `Ask: never` entries, show each entry's current value in the app and its default, and accept "default" or "listo" (keep everything left as it is).
- Ask in the user's language; at most 4 questions per interaction when a multi-question UI exists, otherwise one at a time.
- A size in centimeters is `N * DotarSizes.perCentimeter` logical px. When a measure is ambiguous (a length unit for something that only has a duration, say), ask one question before applying it.

## Decision Gates

| Situation | Mode |
|---|---|
| App without a Dotar dependency, asking for the whole design | Add dependencies, then Default integration |
| App without a Dotar dependency, asking for one tool (animated number, bottom bar) | Add only `dotar_widgets`, apply only that tool's catalog entries, and mention that "integrá el diseño Dotar" wires the rest |
| User asks for animated numbers | Apply the `animated number` section: its **Integration** entry names the numbers, then its other entries |
| Dependency added, or app not yet wired to the shell | Default integration |
| User asks to customize | Customization round |
| User names a bottom bar layout: curved ("curvo", "como DEAM-Resto") or pill ("píldora", "como InvoiceLens") | Set `DotarBottomBar.style` to it (add the bar first by its **Integration** entry when the app has none), then offer the round for the bottom bar section only |
| Upgrade asked, or `ref` changed | Move every Dotar `ref` together; Default integration for entries new in the catalog, then offer the round for those entries only |

## Execution Steps

1. If the app has no Dotar dependency: resolve `ref` (Hard Rules); for the whole design add `dotar_ui` when the repository has `packages/dotar_ui`, otherwise `dotar_theme`, `dotar_menu` and `dotar_widgets`; for one tool add only `dotar_widgets`; run `flutter pub get`. Add a package missing from an app integrated earlier, such as `dotar_widgets` for the bottom bar, with the `ref` the others use.
2. Locate and read the catalog (Hard Rules); keep only the sections of the packages the app depends on, directly or through `dotar_ui`.
3. Default integration: for each entry in catalog order, apply its **Default integration**, deriving app data (screens, auth, logo, version, mode, brand) from the app's code; leave an optional entry out when the app has nothing for it.
4. Run `flutter analyze` and the app's tests.
5. End the integration by telling the user it uses defaults and that "personalizar Dotar" starts the customization round.
6. Customization round: walk the catalog entries in order with their **Ask**; apply only the answers that change something; rerun step 4.

## Output Contract

Return:
- Packages and `ref` added or used, and the catalog read (pinned checkout path or bundled fallback).
- One line per entry applied: `Class.parameter` or `Integration: ...` → `default` or the chosen value.
- Entries left out and why.
- Files changed and the observed result of each check.
- In integration mode, the hint to say "personalizar Dotar".

## References

- `assets/dependency.yaml` — the pubspec block for the Dotar packages.
- `references/catalog.md` — every configurable option with its default, default integration and question; kept in step with the code by the repository's `test/integration_catalog_test.dart`.
