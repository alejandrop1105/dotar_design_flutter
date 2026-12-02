import 'package:dotar_menu/dotar_menu.dart';
import 'package:dotar_theme/dotar_theme.dart';
import 'package:dotar_tokens/dotar_tokens.dart';
import 'package:flutter/material.dart';

import 'brand_picker.dart';
import 'pages/bottom_bar_page.dart';
import 'pages/menu_page.dart';
import 'pages/numbers_page.dart';
import 'pages/themes_page.dart';
import 'pages/tokens_page.dart';

void main() => runApp(const PreviewApp());

/// The pages of the preview, one menu entry each.
enum PreviewPage {
  tokens('Tokens', Icons.palette_rounded),
  themes('Temas', Icons.contrast_rounded),
  bottomBar('Barra inferior', Icons.call_to_action_rounded),
  numbers('Números', Icons.onetwothree_rounded),
  menu('Menú', Icons.menu_open_rounded);

  const PreviewPage(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// The design system as the packages draw it now: the app owns the mode and
/// the brand, as any Dotar app does.
class PreviewApp extends StatefulWidget {
  const PreviewApp({super.key});

  @override
  State<PreviewApp> createState() => _PreviewAppState();
}

class _PreviewAppState extends State<PreviewApp> {
  var _mode = ThemeMode.light;
  var _brand = DotarColors.brandDefault;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dotar Design',
      debugShowCheckedModeBanner: false,
      theme: DotarTheme.light(brand: _brand),
      darkTheme: DotarTheme.dark(brand: _brand),
      themeMode: _mode,
      home: PreviewHome(
        isDark: _mode == ThemeMode.dark,
        onModeChanged: (dark) =>
            setState(() => _mode = dark ? ThemeMode.dark : ThemeMode.light),
        brand: _brand,
        onBrandChanged: (brand) => setState(() => _brand = brand),
      ),
    );
  }
}

class PreviewHome extends StatefulWidget {
  const PreviewHome({
    super.key,
    required this.isDark,
    required this.onModeChanged,
    required this.brand,
    required this.onBrandChanged,
  });

  final bool isDark;
  final ValueChanged<bool> onModeChanged;
  final Color brand;
  final ValueChanged<Color> onBrandChanged;

  @override
  State<PreviewHome> createState() => _PreviewHomeState();
}

class _PreviewHomeState extends State<PreviewHome> {
  final _menu = DotarMenuController();
  var _page = PreviewPage.tokens;

  @override
  void dispose() {
    _menu.dispose();
    super.dispose();
  }

  Widget _body() => switch (_page) {
    PreviewPage.tokens => const TokensPage(),
    PreviewPage.themes => ThemesPage(brand: widget.brand),
    PreviewPage.bottomBar => const BottomBarPage(),
    PreviewPage.numbers => const NumbersPage(),
    PreviewPage.menu => const MenuPage(),
  };

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    return ListenableBuilder(
      listenable: _menu,
      builder: (context, child) => PopScope(
        canPop: !_menu.isOpen,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _menu.close();
        },
        child: child!,
      ),
      child: DotarMenuShell(
        controller: _menu,
        menu: DotarMenu(
          user: const DotarMenuUser(
            name: 'Dotar Design',
            subtitle: 'Vista previa',
          ),
          items: [
            for (final page in PreviewPage.values)
              DotarMenuItem(
                icon: page.icon,
                label: page.label,
                onTap: () => setState(() => _page = page),
                selected: _page == page,
              ),
          ],
          modeSwitch: DotarMenuModeSwitch(
            isDark: isDark,
            onChanged: widget.onModeChanged,
          ),
          version: '0.3.0',
        ),
        child: Scaffold(
          appBar: AppBar(
            leading: Builder(
              builder: (context) => IconButton(
                tooltip: 'Menú',
                icon: const Icon(Icons.menu_rounded),
                onPressed: () => DotarMenuController.of(context).toggle(),
              ),
            ),
            title: Text(_page.label),
            actions: [
              BrandPicker(
                brand: widget.brand,
                onChanged: widget.onBrandChanged,
              ),
              IconButton(
                tooltip: isDark ? 'Modo claro' : 'Modo oscuro',
                icon: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                ),
                onPressed: () => widget.onModeChanged(!isDark),
              ),
              const SizedBox(width: DotarSpacing.sm),
            ],
          ),
          body: _body(),
        ),
      ),
    );
  }
}
