---
name: dotar-design-integration
description: "Trigger: dotar_design* dependency, dotar_design_flutter git url, integrate/upgrade Dotar design, personalizar Dotar. Integrate with defaults; customize by a question round."
license: MIT
metadata:
  author: "alejandrop1105"
  version: "1.0"
---

## Activation Contract

Load this skill when, in a Flutter app:
- a `pubspec.yaml` gains, has or upgrades a dependency named `dotar_design*` or whose git `url` contains `dotar_design` (packages `dotar_menu`, `dotar_ui`, ...);
- the user asks to customize the Dotar design ("personalizar Dotar", "personalizar el menú", "customize dotar").

## Hard Rules

- Read the catalog of the version the app resolves, never from memory: in `.dart_tool/package_config.json`, take the `rootUri` of a package from the `dotar_design_flutter` checkout, go up to the checkout root, and read `skills/dotar-design-integration/references/catalog.md` there. Use this skill's `references/catalog.md` only when that file is missing, and say so.
- Configure only through the packages' public parameters. Never edit, copy or fork package code.
- Integration asks no questions: it applies each entry's **Default integration**. Only the customization round asks.
- In the customization round, skip `Ask: never` entries, show each entry's current value in the app and its default, and accept "default" or "listo" (keep everything left as it is).
- Ask in the user's language; at most 4 questions per interaction when a multi-question UI exists, otherwise one at a time.

## Decision Gates

| Situation | Mode |
|---|---|
| Dependency added, or app not yet wired to the shell | Default integration |
| User asks to customize | Customization round |
| Dependency upgraded (`ref` changed) | Default integration for entries new in the catalog, then offer the round for those entries only |

## Execution Steps

1. Locate and read the catalog (Hard Rules); keep only the sections of the packages the app depends on, directly or through `dotar_ui`.
2. Default integration: for each entry in catalog order, apply its **Default integration**, deriving app data (screens, auth, logo, version, mode) from the app's code; leave an optional entry out when the app has nothing for it.
3. Run `flutter analyze` and the app's tests.
4. End the integration by telling the user it uses defaults and that "personalizar Dotar" starts the customization round.
5. Customization round: walk the catalog entries in order with their **Ask**; apply only the answers that change something; rerun step 3.

## Output Contract

Return:
- Catalog used (pinned checkout path or bundled fallback) and its packages.
- One line per entry applied: `Class.parameter` or `Integration: ...` → `default` or the chosen value.
- Entries left out and why.
- Files changed and the observed result of each check.
- In integration mode, the hint to say "personalizar Dotar".

## References

- `references/catalog.md` — every configurable option with its default, default integration and question; kept in step with the code by the repository's `test/integration_catalog_test.dart`.
