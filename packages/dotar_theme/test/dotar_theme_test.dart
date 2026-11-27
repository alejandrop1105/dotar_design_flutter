import 'dart:convert';

import 'package:dotar_theme/dotar_theme.dart';
import 'package:dotar_tokens/dotar_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('brightness', () {
    test('light() is light and dark() is dark', () {
      expect(DotarTheme.light().brightness, Brightness.light);
      expect(DotarTheme.dark().brightness, Brightness.dark);
    });
  });

  group('brand', () {
    test('without one, both themes use Rgb(24, 84, 156) as primary', () {
      expect(DotarTheme.light().colorScheme.primary, DotarColors.brandDefault);
      expect(DotarTheme.dark().colorScheme.primary, DotarColors.brandDefault);
      expect(DotarColors.brandDefault, const Color.fromARGB(255, 24, 84, 156));
    });

    test('an app\'s own brand is the primary of both themes', () {
      const brand = Color(0xFFF06D42);
      expect(DotarTheme.light(brand: brand).colorScheme.primary, brand);
      expect(DotarTheme.dark(brand: brand).colorScheme.primary, brand);
    });

    test(
      'text on the brand is white on a dark brand, black on a light one',
      () {
        expect(DotarTheme.light().colorScheme.onPrimary, Colors.white);
        expect(DotarTheme.dark().colorScheme.onPrimary, Colors.white);
        const light = Color(0xFFFFE082);
        expect(
          DotarTheme.light(brand: light).colorScheme.onPrimary,
          Colors.black,
        );
        expect(
          DotarTheme.dark(brand: light).colorScheme.onPrimary,
          Colors.black,
        );
      },
    );
  });

  group('onBrand', () {
    test('is white on a dark brand and black on a light one', () {
      expect(DotarTheme.onBrand(DotarColors.brandDefault), Colors.white);
      expect(DotarTheme.onBrand(const Color(0xFFFFE082)), Colors.black);
    });
  });

  group('font', () {
    test(
      'every text style of both themes is the bundled Plus Jakarta Sans',
      () {
        for (final theme in [DotarTheme.light(), DotarTheme.dark()]) {
          final styles = [
            theme.textTheme.displayLarge,
            theme.textTheme.titleMedium,
            theme.textTheme.bodyMedium,
            theme.textTheme.labelSmall,
          ];
          for (final style in styles) {
            expect(style?.fontFamily, 'packages/dotar_theme/PlusJakartaSans');
          }
        }
      },
    );

    test('DotarFonts names the bundled family', () {
      expect(DotarFonts.package, 'dotar_theme');
      expect(DotarFonts.family, DotarTypography.family);
    });

    test('the five weights are bundled font files that load', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final manifest =
          jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
      final family =
          manifest.cast<Map<String, dynamic>>().singleWhere(
                // Bare here, where this package is the app; an app sees it
                // as packages/dotar_theme/PlusJakartaSans.
                (f) => (f['family'] as String).endsWith('PlusJakartaSans'),
              )['fonts']
              as List;
      final weights = {
        for (final font in family.cast<Map<String, dynamic>>())
          font['weight'] as int? ?? 400: font['asset'] as String,
      };
      expect(weights.keys, unorderedEquals([400, 500, 600, 700, 800]));

      final loader = FontLoader('PlusJakartaSansCheck');
      for (final asset in weights.values) {
        loader.addFont(rootBundle.load(asset));
      }
      await loader.load();
    });
  });
}
