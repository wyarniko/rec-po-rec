import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

import '../widget/settings/test_wallpaper.dart';

/// WCAG contrast of two colors.
double _contrast(Color a, Color b) {
  final (light, dark) = (a.computeLuminance(), b.computeLuminance());
  final (high, low) = light > dark ? (light, dark) : (dark, light);

  return (high + 0.05) / (low + 0.05);
}

void main() {
  final blue = testWallpaper(260);

  for (final brightness in Brightness.values) {
    group(brightness.name, () {
      final plum = AppTheme.of(brightness);
      final theme = AppTheme.of(brightness, wallpaper: blue);
      final colors = WallpaperColors(blue, brightness);

      test('the accent and the lights come from the wallpaper', () {
        final glass = theme.extension<GlassStyle>()!;

        expect(theme.colorScheme.primary, colors.accent);
        expect(theme.colorScheme.primary, isNot(plum.colorScheme.primary));
        expect(glass.glows, colors.glows);
        expect(glass.glows, isNot(plum.extension<GlassStyle>()!.glows));
        expect(theme.colorScheme.brightness, brightness);
      });

      test('white text reads on the prominent action', () {
        final palette = theme.extension<AppPalette>()!;

        expect(
          _contrast(palette.accentFill, palette.onAccentFill),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('grades and word states keep their colors', () {
        final palette = theme.extension<AppPalette>()!;
        final plumPalette = plum.extension<AppPalette>()!;

        expect(palette.know, plumPalette.know);
        expect(palette.dontKnow, plumPalette.dontKnow);
        expect(
          theme.extension<WordStateColors>()!.foreground,
          plum.extension<WordStateColors>()!.foreground,
        );
      });
    });
  }

  test('palettes with the same hues are equal', () {
    expect(testWallpaper(120), testWallpaper(120));
    expect(testWallpaper(120), isNot(testWallpaper(200)));
  });
}
