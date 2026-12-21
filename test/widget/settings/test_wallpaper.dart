import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:rec_po_rec/core/theme/wallpaper_palette.dart';

/// A wallpaper palette around [hue], shaped like the ones Android derives.
WallpaperPalette testWallpaper(double hue) => WallpaperPalette(
  primary: TonalPalette.of(hue, 48),
  secondary: TonalPalette.of(hue, 16),
  tertiary: TonalPalette.of(hue + 60, 24),
  neutral: TonalPalette.of(hue, 4),
  neutralVariant: TonalPalette.of(hue, 8),
);
