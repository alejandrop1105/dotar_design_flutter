# Integration catalog

Every option an app configures, per package, in the order the customization round asks them. Each entry gives:

- **Default**: what the package does when the app passes nothing.
- **Default integration**: what the agent does without asking.
- **Ask**: the question for the customization round; `never` means wiring the agent always does itself.

`### \`Class.parameter\`` headings are checked against the code by `test/integration_catalog_test.dart`: every public constructor parameter needs one, and none may name a parameter that is gone. `### Integration:` entries are app wiring with no parameter of their own.

## dotar_theme

### Integration: app theme
- Default integration: `MaterialApp(theme: DotarTheme.light(brand: ...), darkTheme: DotarTheme.dark(brand: ...))`, keeping the app's own `themeMode`; drop the app's previous `ThemeData` only where these replace it.
- Ask: Use the Dotar themes for the whole app, or keep the app's own ThemeData (the menu works with either)?

### `DotarTheme.brand`
- Default: `DotarColors.brandDefault`, Rgb(24, 84, 156) = `0xFF18549C`.
- Default integration: the app's current primary or seed color when it has one; otherwise the default.
- Ask: Which brand color: the app's own (which), or the Dotar default Rgb(24, 84, 156)?

## dotar_menu

### Integration: shell placement
- Default integration: wrap the app's home `Scaffold` (or the router's shell route) in one `DotarMenuShell`, once, above every screen that shows the menu.
- Ask: Which screens show the menu: all of them, or only some (which)?

### `DotarMenuShell.controller`
- Default: required.
- Default integration: one `DotarMenuController` owned by the `State` that builds the shell, disposed with it.
- Ask: never.

### `DotarMenuController.isOpen`
- Default: `false`, the app starts with the menu closed.
- Default integration: leave it.
- Ask: never.

### `DotarMenuScope.controller`
- Default: the shell sets its own scope over the menu and the app.
- Default integration: none; add a `DotarMenuScope` only when a widget above the shell needs the controller.
- Ask: never.

### `DotarMenuScope.child`
- Default: required with a scope.
- Default integration: none (see `DotarMenuScope.controller`).
- Ask: never.

### `DotarMenuShell.menu`
- Default: required.
- Default integration: a `DotarMenu` configured by the entries below.
- Ask: never.

### `DotarMenuShell.child`
- Default: required.
- Default integration: the app's existing `Scaffold`; it keeps its own SnackBars.
- Ask: never.

### Integration: open button
- Default integration: an `IconButton(Icons.menu)` as the `AppBar`'s `leading`, calling `DotarMenuController.of(context).toggle()`.
- Ask: Where does the button that opens the menu go: the AppBar's leading, or somewhere else?

### Integration: back button
- Default integration: a `PopScope` that closes the open menu instead of leaving the page (README, "The back button"); with a custom back dispatcher, check `isOpen` there instead.
- Ask: Should back close the open menu first? Does the app have its own back dispatcher?

### `DotarMenu.header`
- Default: none, a 50 px gap.
- Default integration: the app's logo if it has one in its assets, 72 px tall; otherwise none.
- Ask: What goes at the top of the menu: the logo (which asset, what height), another widget, or nothing?

### `DotarMenu.user`
- Default: none, no user block.
- Default integration: a `DotarMenuUser` from the app's signed-in user when the app has authentication; otherwise none.
- Ask: Show the signed-in user? Where do its name, subtitle and photo come from?

### `DotarMenuUser.name`
- Default: required with a user.
- Default integration: the signed-in user's full name.
- Ask: Which field is the name?

### `DotarMenuUser.subtitle`
- Default: none.
- Default integration: the user's role when the app has one.
- Ask: What goes under the name: role, email, branch, nothing?

### `DotarMenuUser.avatarUrl`
- Default: none, the avatar shows the initials.
- Default integration: the user's photo URL when the app has one.
- Ask: Photo or initials? Which field holds the photo URL?

### `DotarMenu.onLogout`
- Default: none, no logout entry.
- Default integration: the app's existing logout action when it has one.
- Ask: Show logout? What must it do (clear session, go to login)?

### `DotarMenu.logoutLabel`
- Default: `'Cerrar Sesión'`.
- Default integration: leave it.
- Ask: Keep "Cerrar Sesión" or use another label?

### `DotarMenu.items`
- Default: empty.
- Default integration: one `DotarMenuItem` per top-level screen of the app's navigation, in its current order.
- Ask: Which entries go in the menu, in what order, and grouped into which sections?

### `DotarMenuItem.icon`
- Default: required.
- Default integration: the icon the app already uses for that screen, else the closest `Icons.*_rounded`.
- Ask: Any icon to change?

### `DotarMenuItem.label`
- Default: required.
- Default integration: the screen's current title.
- Ask: Any label to change?

### `DotarMenuItem.onTap`
- Default: required.
- Default integration: navigate to the screen with the app's router.
- Ask: never.

### `DotarMenuItem.visible`
- Default: `true`.
- Default integration: the app's existing permission or setting that hides the screen, if any.
- Ask: Does any entry depend on a permission, role or setting?

### `DotarMenuItem.selected`
- Default: `false`.
- Default integration: `true` for the entry whose route is the current one.
- Ask: Mark the current screen's entry as selected?

### `DotarMenuSection.title`
- Default: required with a section.
- Default integration: no sections.
- Ask: Section titles, if entries are grouped?

### `DotarMenuSection.items`
- Default: required with a section.
- Default integration: no sections.
- Ask: Which entries go in each section?

### `DotarMenu.bottomItems`
- Default: empty.
- Default integration: settings, help or server screens, if the app has them; otherwise empty.
- Ask: Which entries go at the bottom (settings, help, server)?

### `DotarMenu.modeSwitch`
- Default: none, no switch.
- Default integration: a `DotarMenuModeSwitch` when the app already switches between light and dark; otherwise none.
- Ask: Show the light/dark switch?

### `DotarMenuModeSwitch.isDark`
- Default: required with a switch.
- Default integration: the app's current mode.
- Ask: never.

### `DotarMenuModeSwitch.onChanged`
- Default: required with a switch.
- Default integration: the app's existing mode setter, persisted as it already persists it.
- Ask: never.

### `DotarMenuModeSwitch.label`
- Default: `'Modo'`.
- Default integration: leave it.
- Ask: Keep "Modo" or use another label?

### `DotarMenu.version`
- Default: none, no version under the signature.
- Default integration: the app's version from `package_info_plus` if the app uses it, else its `pubspec.yaml` version.
- Ask: Show the app's version? From where?

### `DotarMenu.brandColor`
- Default: the theme's `colorScheme.primary`.
- Default integration: leave it, so the app's own primary color is the brand.
- Ask: Keep the app's primary color as the brand, or set another (which)?

### `DotarMenu.brandLightColor`
- Default: `brandColor` lightened 20% toward white.
- Default integration: leave it.
- Ask: Keep the lightened brand for the third orb, or set another color?

### `DotarMenuShell.duration`
- Default: 300 ms.
- Default integration: leave it.
- Ask: Keep the 300 ms open/close?

### `DotarMenuShell.curve`
- Default: `Curves.easeInOut`.
- Default integration: leave it.
- Ask: Keep the easeInOut curve?

### `DotarMenuShell.slide`
- Default: 250 px right.
- Default integration: leave it.
- Ask: Keep the 250 px slide?

### `DotarMenuShell.lift`
- Default: 30 px up.
- Default integration: leave it.
- Ask: Keep the 30 px lift?

### `DotarMenuShell.scale`
- Default: 0.85.
- Default integration: leave it.
- Ask: Keep the open app at 85%?

### `DotarMenuShell.rotation`
- Default: 0.1745 rad (~10°).
- Default integration: leave it.
- Ask: Keep the ~10° tilt?

### `DotarMenuShell.borderRadius`
- Default: 30 px.
- Default integration: leave it.
- Ask: Keep the 30 px corners on the open app?

### `DotarMenuShell.backgroundColor`
- Default: `0xFF1E1E2C`, the menu's dark base.
- Default integration: leave it.
- Ask: Keep the menu's dark background behind the open app?

### `DotarMenuShell.closeOnSwipe`
- Default: `true`: with the menu open, a swipe left (on the menu or the app) closes it; the app follows the finger and springs back when the swipe falls short of half the way and was not flung (`DotarShell.swipeCloseFraction`, `DotarShell.swipeCloseVelocity`). A swipe right does nothing; a tap on the app still closes it.
- Default integration: leave it. The Android back gesture (swipe right from the edge) belongs to the app's `PopScope`, not to the shell.
- Ask: Close the open menu with a swipe left, or only with a tap on the app?

### `DotarMenuShell.openOnSwipe`
- Default: `true`: with the menu closed, a swipe right on the app opens it; the app follows the finger and opens when the swipe passes half the way or is flung right, otherwise it springs back (`DotarShell.swipeCloseFraction`, `DotarShell.swipeCloseVelocity`). A swipe left does nothing. A horizontal scrollable inside the app keeps its own drags.
- Default integration: leave it.
- Ask: Open the menu with a swipe right, or only with the button?

### `DotarMenuShell.bottomBar`
- Default: none.
- Default integration: the app's `DotarBottomBar` when the shell covers the screens that show it, so the page runs behind its curve on all of them and the bar moves aside with the app; see Integration: bottom bar.
- Ask: never.

## dotar_widgets: bottom bar

### Integration: bottom bar
- Default integration: when the app already has a bottom navigation (`BottomNavigationBar`, `NavigationBar` or its own), replace it with one `DotarBottomBar` keeping its tabs, their order and their navigation; otherwise none. With the curved layout, the page has to run behind the bar to show through the curve: when the app has a `DotarMenuShell`, pass the bar as its `bottomBar`; otherwise give the bar's `Scaffold` `extendBody: true`. Never put the bar below the page in a `Column` over a solid background: the curve then shows that background.
- Ask: Should the app have a bottom bar? On which screens?

### `DotarBottomBar.style`
- Default: `DotarBottomBarStyle.curved`.
- Default integration: leave it.
- Ask: Which bottom bar design: curved, as DEAM-Resto (a brand-colored bar with a notch; the selected tab rises in a circle that slides to the tapped one, the others at half opacity, labels under the icons), or pill, as InvoiceLens (a floating rounded bar; the selected tab on a soft brand circle, icons only, an optional round action button in the middle)?

### `DotarBottomBar.items`
- Default: required, at least one.
- Default integration: the app's current bottom tabs, in order.
- Ask: Which tabs, in what order?

### `DotarBottomBarItem.icon`
- Default: required.
- Default integration: the icon the tab already has, else the closest `Icons.*_rounded`.
- Ask: Any tab icon to change?

### `DotarBottomBarItem.label`
- Default: required.
- Default integration: the tab's current title; upper case in the curved layout, as DEAM-Resto writes them ("MESAS", "PEDIDOS").
- Ask: Any tab label to change?

### `DotarBottomBar.currentIndex`
- Default: required.
- Default integration: the index of the tab whose route is the current one.
- Ask: never.

### `DotarBottomBar.onTap`
- Default: required.
- Default integration: navigate to the tab's route with the app's router (`StatefulNavigationShell.goBranch` or `context.go`).
- Ask: never.

### `DotarBottomBar.action`
- Default: none. Pill layout only; the curved layout asserts without one.
- Default integration: with the pill layout, the app's main create action (its `FloatingActionButton`, say) when it has one; otherwise none.
- Ask: (pill only) A round button in the middle of the bar? What does it do?

### `DotarBottomBarAction.icon`
- Default: required with an action.
- Default integration: the action's current icon, else `Icons.add_rounded`.
- Ask: Which icon for the middle button?

### `DotarBottomBarAction.label`
- Default: required with an action.
- Default integration: the action's current tooltip or name ("Nueva carga").
- Ask: What is the middle button called (its tooltip, read aloud by screen readers)?

### `DotarBottomBarAction.onPressed`
- Default: required with an action.
- Default integration: the app's existing handler for that action.
- Ask: never.

### `DotarBottomBar.brandColor`
- Default: the theme's `colorScheme.primary`.
- Default integration: leave it.
- Ask: Keep the app's brand for the bar, or set another color?

## dotar_widgets: animated number

### Integration: animated number
- Default integration: none; an app opts in number by number. When asked, wrap the `Text` that shows each chosen number in a `DotarAnimatedNumber`, keeping the app's formatter and style.
- Ask: Which numbers should count to their new value when they change (totals, prices, quantities, stock)?

### `DotarAnimatedNumber.value`
- Default: required.
- Default integration: the number the `Text` showed, as a `double`.
- Ask: never.

### `DotarAnimatedNumber.formatValue`
- Default: two decimals.
- Default integration: the formatter the app already uses for that number (a currency `NumberFormat`, say).
- Ask: Keep the format the app shows now?

### `DotarAnimatedNumber.style`
- Default: the surrounding text style.
- Default integration: the style the `Text` had.
- Ask: never.

### `DotarAnimatedNumber.prefix`
- Default: none.
- Default integration: what the app printed before the number, when its formatter does not.
- Ask: never.

### `DotarAnimatedNumber.suffix`
- Default: none.
- Default integration: what the app printed after the number, when its formatter does not.
- Ask: never.

### `DotarAnimatedNumber.textAlign`
- Default: the surrounding alignment.
- Default integration: the alignment the `Text` had.
- Ask: never.

### `DotarAnimatedNumber.duration`
- Default: `DotarMotion.numberChange`, 400 ms, as DEAM-Resto.
- Default integration: leave it.
- Ask: How long should the count take? (0.4 s by default.)

### `DotarAnimatedNumber.curve`
- Default: `DotarMotion.numberChangeCurve`, easeOutCubic.
- Default integration: leave it.
- Ask: never.

### `DotarAnimatedNumber.maxWidth`
- Default: none, the width the number needs.
- Default integration: none.
- Ask: Should the number have a maximum width, shrinking to fit instead of overflowing? A width in centimeters is `N * DotarSizes.perCentimeter` (3 cm ≈ 113 logical px).
