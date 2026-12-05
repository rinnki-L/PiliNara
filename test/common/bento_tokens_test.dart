import 'dart:io';
import 'dart:math' as math;

import 'package:PiliPlus/common/bento_tokens.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color foreground, Color background) {
  final a = foreground.computeLuminance();
  final b = background.computeLuminance();
  final lighter = math.max(a, b);
  final darker = math.min(a, b);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('Bento token contrast', () {
    for (final entry in [
      ('light', BentoTokens.light),
      ('dark', BentoTokens.dark),
    ]) {
      final label = entry.$1;
      final tokens = entry.$2;

      test('$label body copy meets 4.5:1 on card and page', () {
        for (final surface in [tokens.cardSurface, tokens.pageBackground]) {
          expect(
            _contrast(tokens.textPrimary, surface),
            greaterThanOrEqualTo(4.5),
            reason: 'primary text on $surface',
          );
          expect(
            _contrast(tokens.textSecondary, surface),
            greaterThanOrEqualTo(4.5),
            reason: 'secondary text on $surface',
          );
        }
      });

      test('$label accent and focus ring meet 3:1', () {
        for (final surface in [tokens.cardSurface, tokens.pageBackground]) {
          expect(
            _contrast(tokens.accent, surface),
            greaterThanOrEqualTo(3),
            reason: 'accent on $surface',
          );
          expect(
            _contrast(tokens.focusRing, surface),
            greaterThanOrEqualTo(3),
            reason: 'focus ring on $surface',
          );
        }
      });
    }

    test('light and dark palettes are paired one-to-one', () {
      final light = <Color>[
        BentoTokens.light.pageBackground,
        BentoTokens.light.cardSurface,
        BentoTokens.light.cardSurfaceHover,
        BentoTokens.light.cardSurfaceRaised,
        BentoTokens.light.accent,
        BentoTokens.light.accentSoft,
        BentoTokens.light.onAccent,
        BentoTokens.light.textPrimary,
        BentoTokens.light.textSecondary,
        BentoTokens.light.border,
        BentoTokens.light.borderStrong,
        BentoTokens.light.shadow,
        BentoTokens.light.focusRing,
        BentoTokens.light.iconTile,
        BentoTokens.light.success,
        BentoTokens.light.warning,
        BentoTokens.light.error,
      ];
      final dark = <Color>[
        BentoTokens.dark.pageBackground,
        BentoTokens.dark.cardSurface,
        BentoTokens.dark.cardSurfaceHover,
        BentoTokens.dark.cardSurfaceRaised,
        BentoTokens.dark.accent,
        BentoTokens.dark.accentSoft,
        BentoTokens.dark.onAccent,
        BentoTokens.dark.textPrimary,
        BentoTokens.dark.textSecondary,
        BentoTokens.dark.border,
        BentoTokens.dark.borderStrong,
        BentoTokens.dark.shadow,
        BentoTokens.dark.focusRing,
        BentoTokens.dark.iconTile,
        BentoTokens.dark.success,
        BentoTokens.dark.warning,
        BentoTokens.dark.error,
      ];
      expect(light.length, dark.length);
      for (var i = 0; i < light.length; i++) {
        expect(
          dark[i],
          isNot(light[i]),
          reason: 'dark token $i should differ from light',
        );
      }
    });
  });

  group('Bento breakpoints', () {
    test('360 / 768 / 1440 map to 1 / 2 / 4 columns', () {
      expect(BentoTokens.columnsFor(360), 1);
      expect(BentoTokens.columnsFor(768), 2);
      expect(BentoTokens.columnsFor(1440), 4);
    });
  });

  test('shared card radii follow the Bento scale', () {
    expect(Style.imgRadius.x, BentoTokens.radiusSmall);
    expect(Style.bottomSheetRadius.topLeft.x, BentoTokens.radiusLarge);
  });

  testWidgets('ThemeData extension resolves a dynamic accent', (tester) async {
    const dynamicAccent = Color(0xFF1F8A5B);
    final resolved = BentoTokens.light.copyWith(
      accent: dynamicAccent,
      focusRing: dynamicAccent,
    );
    late BentoTokens fromContext;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          extensions: [BentoThemeData(tokens: resolved)],
        ),
        home: Builder(
          builder: (context) {
            fromContext = BentoTokens.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(fromContext.accent, dynamicAccent);
    expect(fromContext.focusRing, dynamicAccent);
    expect(fromContext.pageBackground, BentoTokens.light.pageBackground);
    expect(fromContext.cardSurface, BentoTokens.light.cardSurface);
  });

  test('Bento widget files contain no hard-coded hex colors', () {
    final hex = RegExp(
      r'#[0-9A-Fa-f]{6}|Color\(0x[0-9A-Fa-f]{8}\)',
    );
    final roots = [
      Directory('lib/common/widgets/bento'),
      Directory('lib/pages/mine'),
    ];
    final files = roots
        .expand(
          (root) => root
              .listSync(recursive: true)
              .whereType<File>()
              .where((file) => file.path.endsWith('.dart')),
        )
        .toList();
    expect(files, isNotEmpty);
    for (final file in files) {
      expect(
        hex.hasMatch(file.readAsStringSync()),
        isFalse,
        reason: 'Hex color outside bento_tokens.dart: ${file.path}',
      );
    }
  });
}
