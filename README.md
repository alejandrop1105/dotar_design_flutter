# dotar_design_flutter

Dotar Soluciones' design system for Flutter: one repository, several packages, so every company app shares the same look, the same API and the same signature animations.

The migration from [`dotar_flutter_menu`](https://github.com/alejandrop1105/dotar_flutter_menu) follows [PLAN.md](PLAN.md).

## Packages

| Package | Content |
|---|---|
| [`packages/dotar_menu`](packages/dotar_menu) | The animated side menu: `DotarMenuShell`, `DotarMenu`, `DotarMenuController` and friends, moved as-is from `dotar_flutter_menu` 0.2.2 |

More packages (`dotar_tokens`, `dotar_theme`, `dotar_motion`, `dotar_widgets`, `dotar_ui`) arrive in the next phases of the plan.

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

[`skills/dotar-design-integration`](skills/dotar-design-integration/SKILL.md) is an agent skill for the apps that use these packages. Install it once in the agent's global skills folder (for Claude Code, copy the folder to `~/.claude/skills/`). It activates when an app depends on a `dotar_design*` package or on this repository's git URL:

- **Integration** wires the packages with their defaults, asking nothing.
- **Customization**, started by saying "personalizar Dotar", asks about every option of the version the app pins.

The options live in [`references/catalog.md`](skills/dotar-design-integration/references/catalog.md). `test/integration_catalog_test.dart` fails when a public constructor parameter has no entry there, or an entry names a parameter that is gone, so the round always matches the code.

## Example

`example/` is a minimal app using the packages. It carries no platform folders: add the ones to run it on with `flutter create --platforms=windows .` inside `example/` (they are git-ignored).

## Develop

The repository is a Dart pub workspace: one `flutter pub get` at the root resolves every package and the example.

```sh
flutter pub get
flutter analyze
dart test                                 # the integration catalog
cd packages/dotar_menu && flutter test
```

## License

MIT, see [LICENSE](LICENSE). The bundled Plus Jakarta Sans fonts keep their own license, the SIL Open Font License ([packages/dotar_menu/fonts/OFL.txt](packages/dotar_menu/fonts/OFL.txt)).
