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

## Example

`example/` is a minimal app using the packages. It carries no platform folders: add the ones to run it on with `flutter create --platforms=windows .` inside `example/` (they are git-ignored).

## Develop

The repository is a Dart pub workspace: one `flutter pub get` at the root resolves every package and the example.

```sh
flutter pub get
flutter analyze
cd packages/dotar_menu && flutter test
```

## License

MIT, see [LICENSE](LICENSE). The bundled Plus Jakarta Sans fonts keep their own license, the SIL Open Font License ([packages/dotar_menu/fonts/OFL.txt](packages/dotar_menu/fonts/OFL.txt)).
