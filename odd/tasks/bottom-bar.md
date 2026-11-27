# Bottom bar with selectable layouts

Objective: a `DotarBottomBar` in `dotar_widgets` with the bottom bar layouts the company apps use today, chosen by the app and by the integration skill. Branch `feat/bottom-bar`; delivery `ask-on-risk`; runners: `flutter test` per package, `dart test` at the root, `flutter analyze` at the root.

## Specs

- **S1 Layouts.** "me gustaria que el componente pueda manejar distintos tipos de layout de menu bottoms": one widget, `DotarBottomBar`, with a `style` per layout; `items`, `currentIndex` and `onTap` shared by all.
- **S2 Curved (DEAM-Resto).** "el naranja es del de DeamResto tiene una animacion de icono y transparencia": the brand-colored bar with a curved notch whose raised circle is the selected tab and slides to the tapped one, unselected icons and labels at half opacity, transparent behind. Source: DEAM-Resto `frontendV2/lib/src/features/dashboard/presentation/pages/home_shell.dart` (main fae8c32), drawn by the BSD-2 package `curved_labeled_navigation_bar` 2.0.6; ported into the package with its license and attribution (no new runtime dependency), fixing the item-count bug DEAM-Resto documents (the package reads the count once).
- **S3 Pill (InvoiceLens).** "el azul es de InvoicesLens": a floating rounded bar with a central circular action button and the selected tab on a soft brand circle. Source: InvoiceLens `mobile/lib/app/app_shell.dart` (master d9a2d08). Colors from the app's brand and theme instead of InvoiceLens' fixed palette.
- **S4 Tokens.** Every value of both layouts comes from `dotar_tokens`: no `Color(0x...)` or `Duration(...)` literal in `dotar_widgets`.
- **S5 Skill and catalog.** "puede ser que el usuario diga personalizemos el menu del button con X diseño o Y diseño o que en la ronda de preguntas tambien pregunte que diseño del menu se utilizara": the catalog has the bottom bar entries, its first asking which layout; the skill activates on a request naming a bottom bar layout and applies it.
- **S6 Preview.** The Windows preview app shows both layouts.

## Tasks

| ID | Specs | Route | Status | Commit |
|---|---|---|---|---|
| T1 | S1, S2, S4 | inline | done (8 tests; differential goldens identical) | bb10b91, 7eec01e |
| T2 | S3, S4 | inline | done (8 tests) | bb10b91, 7eec01e |
| T3 | S5 | inline | done (catalog test RED→GREEN) | 17ff9fd |
| T4 | S6 | inline | done (1 test; driven on Windows) | e2d40a9 |

Route: inline. T2 shares T1's public widget and tokens and is ~150 lines, so no parallel-writer reason holds.

## Log

- L1 (2026-11-27, user): "[Image #1] [Image #2] me gustaria que el componente pueda manejar distintos tipos de layout de menu bottoms, te paso dos ejemplos que tenemos actualmente el naranja es del de DeamResto tiene una animacion de icono y transparencia, y el azul es de InvoicesLens , podes sacar el codigo de cada uno desde sus repositorios y agegarlos, puede ser que el usuario diga personalizemos el menu del button con X diseño o Y diseño o que en la ronda de preguntas tambien pregunte que diseño del menu se utilizara"
- L2: Decisions taken without a question (reported to the owner): package `dotar_widgets` (PLAN Phase 5: shared widgets extracted from real apps); port the BSD-2 code instead of depending on it; pill colors from the brand/theme. Style names by shape: `curved`, `pill`.
- L3: Platform values of the port use `defaultTargetPlatform` instead of `universal_io`'s host `Platform`.
- L4: T1 evidence: the original package, configured as DEAM-Resto does, and the port render pixel-identical goldens at rest, mid-animation and after (scratch project, not committed); switching the port to Android geometry makes them differ by 0.46%, so the check is sensitive. The item-count bug is pinned by a test (3→4 tabs keeps the circle and labels at 7/8). A jump to a new count divided 0 by 0 for the circle's sink (NaN); fixed by resetting it after the jump.
- L5: The layout widgets are library-private parts, so the catalog test sees only DotarBottomBar, DotarBottomBarItem and DotarBottomBarAction (11 parameters, all in the catalog).
- L6: T4 evidence: the Windows release build was driven with clicks: both bars render, the curved circle moves to PEDIDOS, the pill marks Historial and its action counts a press. One capture came out in dark mode from the click script, not the app: a capture with no clicks starts light, and the mode tests pass.
- L7: Finding: in the dark theme the pill's soft selection (brand at 10%) is barely visible and its brand icon has low contrast, the same open decision as the dark theme's primary.
- L8: Final checks: analyze clean; catalog 3, tokens 8, theme 8, widgets 17, menu 38, example 7. Assess: medium/under_budget, no review due. Risk: none (no dependency added; third-party code ported with its license).
