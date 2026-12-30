# dotar_design_flutter

Dotar Soluciones' design system for Flutter: one repository, several packages, so every company app shares the same look, the same API and the same signature animations.

The migration from [`dotar_flutter_menu`](https://github.com/alejandrop1105/dotar_flutter_menu) follows [PLAN.md](PLAN.md).

## Packages

| Package | Content |
|---|---|
| [`packages/dotar_tokens`](packages/dotar_tokens) | Every color, size, radius, duration and curve, named by role (`DotarColors`, `DotarTypography`, `DotarSpacing`, `DotarMotion`, ...). The brand default is Rgb(24, 84, 156) |
| [`packages/dotar_theme`](packages/dotar_theme) | `DotarTheme.light()` and `DotarTheme.dark()`, built from the app's brand, and the bundled Plus Jakarta Sans |
| [`packages/dotar_menu`](packages/dotar_menu) | The animated side menu: `DotarMenuShell`, `DotarMenu`, `DotarMenuController` and friends, drawn with the tokens |
| [`packages/dotar_widgets`](packages/dotar_widgets) | Shared widgets extracted from the company apps: `DotarBottomBar`, in the `curved` layout of DEAM-Resto or the `pill` layout of InvoiceLens; `DotarAnimatedNumber`, a number that counts to its new value, as DEAM-Resto's totals (`maxWidth: 3 * DotarSizes.perCentimeter` holds it to 3 cm) |

More packages (`dotar_motion`, `dotar_ui`) arrive in the next phases of the plan.

With the side menu, give the bar to the shell once instead: it keeps the page behind the curve on every screen.

```dart
DotarMenuShell(
  controller: menuController,
  menu: DotarMenu(items: entries),
  bottomBar: DotarBottomBar(items: tabs, currentIndex: index, onTap: goToTab),
  child: page,
)
```

```dart
Scaffold(
  extendBody: true, // the curved bar shows the page behind its curve
  body: page,
  bottomNavigationBar: DotarBottomBar(
    style: DotarBottomBarStyle.curved, // or .pill, with an optional action
    items: const [
      DotarBottomBarItem(icon: Icons.grid_view_rounded, label: 'MESAS'),
      DotarBottomBarItem(icon: Icons.receipt_long_rounded, label: 'PEDIDOS'),
    ],
    currentIndex: index,
    onTap: goToTab,
  ),
)
```

Each app keeps its own brand and passes it to the themes; one that passes none gets Rgb(24, 84, 156):

```dart
MaterialApp(
  theme: DotarTheme.light(brand: myBrand),
  darkTheme: DotarTheme.dark(brand: myBrand),
  themeMode: mode,
)
```

The menu takes the theme's primary color as its brand and stays dark in both modes.

## Install

The repository is public and the packages are not on pub.dev: add one as a git dependency with its `path:`. `flutter pub get` needs no GitHub credentials.

```yaml
dependencies:
  dotar_menu:
    git:
      url: https://github.com/alejandrop1105/dotar_design_flutter.git
      path: packages/dotar_menu
```

[docs/INTEGRATION.md](docs/INTEGRATION.md) still describes `dotar_flutter_menu`; it is rewritten for the new packages before the first release.

## Integrating with an agent

[`skills/dotar-design-integration`](skills/dotar-design-integration/SKILL.md) is an agent skill for the apps that use these packages. Install it once in the agent's global skills folder (for Claude Code, copy the folder to `~/.claude/skills/`). It activates when you ask an app's agent to "integrá el diseño Dotar", or when the app depends on a `dotar_design*` package or on this repository's git URL:

- **Integration** adds the packages (newest `v*` tag, or main's commit while there is none) and wires them with their defaults, asking nothing.
- **Customization**, started by saying "personalizar Dotar", asks about every option of the version the app pins.

The options live in [`references/catalog.md`](skills/dotar-design-integration/references/catalog.md). `test/integration_catalog_test.dart` fails when a public constructor parameter has no entry there, or an entry names a parameter that is gone, so the round always matches the code.

## Preview app

`example/` is a Windows app to see the design as it stands: every token, both themes side by side on sample components, every bottom bar layout working in a phone-sized frame, animated numbers, a brand picker, and the menu, which it is navigated with.

```sh
cd example
flutter run -d windows
```

Its `windows/` folder is committed; other platforms are git-ignored and can be added with `flutter create --platforms=<platform> .` inside `example/`.

## Develop

The repository is a Dart pub workspace: one `flutter pub get` at the root resolves every package and the example.

```sh
flutter pub get
flutter analyze
dart test                                 # the integration catalog
# each package and the preview app test from their own folder:
(cd packages/dotar_tokens && flutter test)
(cd packages/dotar_theme && flutter test)
(cd packages/dotar_widgets && flutter test)
(cd packages/dotar_menu && flutter test)
(cd example && flutter test)
```

## License

MIT, see [LICENSE](LICENSE). The bundled Plus Jakarta Sans fonts keep their own license, the SIL Open Font License ([packages/dotar_theme/fonts/OFL.txt](packages/dotar_theme/fonts/OFL.txt)). The curved bottom bar is ported from `curved_labeled_navigation_bar` under the BSD 2-Clause License ([packages/dotar_widgets/third_party/curved_labeled_navigation_bar/LICENSE](packages/dotar_widgets/third_party/curved_labeled_navigation_bar/LICENSE)).
