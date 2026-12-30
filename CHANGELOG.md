# Changelog

Every package in this workspace shares one version, and each release is a `v*` tag. Pin all of them to the same `ref`: the full commit SHA of the tag, not the tag name. With a tag name, `pub get` fails for an app that depends on `dotar_theme` or `dotar_tokens` directly, because the packages reach each other by path and pub pins those to the commit.

| Version | Tag | Commit |
|---|---|---|
| 0.3.0 | `v0.3.0` | `7262c639553c026fb33b2d25476cacdc76edbfb3` |
| 0.4.0 | `v0.4.0` | `0f37b16f97e353e181990928bec383775149fc19` |

## 0.5.0

### dotar_menu
- `DotarMenuShell.bottomBar`: the app's bottom navigation, given once to the shell and shown over the bottom of every screen. The app runs behind the bar, so the curve of a curved `DotarBottomBar` shows the screen instead of a solid background; the app reads the bar's height as its bottom padding, its SnackBars rise above the bar, and the bar moves aside with the app when the menu opens. An app that draws its bar below the shell, in a `Column`, can drop that wrapper and its background and pass the bar here.

## 0.4.0

### dotar_menu
- `DotarMenuShell.openOnSwipe` (default `true`): with the menu closed, a swipe right on the app opens it, following the finger like the swipe left that closes it. It is on by default, so an app upgrading gets the gesture without changing code; pass `openOnSwipe: false` to keep the menu opening only by its button. A swipe left with the menu closed does nothing, and horizontal scrollables inside the app keep their own drags.
- Fix: the app under the shell keeps its state (text typed, scroll positions, any `State`) while the menu opens, closes or follows a swipe; before, every move rebuilt it from scratch.

## 0.3.0

First release from this workspace. It replaces `dotar_flutter_menu` (last tag `v0.2.2`); that repository is unchanged, so apps pinned to it keep working until they move.

### dotar_tokens (new)
- Role-named design tokens: colors, typography, spacing, sizes, radii, elevation, opacity, motion and the shell geometry.
- `DotarSizes.perCentimeter`, to give sizes in centimeters (`3 * DotarSizes.perCentimeter`).
- `DotarShell.swipeCloseFraction` and `DotarShell.swipeCloseVelocity`, the thresholds for swiping the menu closed.

### dotar_theme (new)
- `DotarTheme.light` and `DotarTheme.dark`, built from the app's brand color (default `#18549C`), with the bundled fonts.
- `DotarTheme.onBrand`, the readable color on top of a brand.

### dotar_menu
- The menu and shell from `dotar_flutter_menu` 0.2.2, unchanged on screen, now drawn with the tokens.
- `DotarMenuShell.closeOnSwipe` (default `true`): with the menu open, a swipe left closes it.

### dotar_widgets (new)
- `DotarBottomBar` with two layouts: `curved` (DEAM-Resto) and `pill` (InvoiceLens).
- `DotarAnimatedNumber`: a number that counts to each new value, as DEAM-Resto's totals do, with an optional `maxWidth`.

### Integration skill
- `skills/dotar-design-integration`: adds the packages from GitHub, applies the defaults, and runs a round of questions on "personalizar Dotar". Its catalog lists every option, and a test keeps it in step with the code.
