import 'dart:async';

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/widgets.dart';
import 'package:rec_po_rec/core/theme/wallpaper_palette.dart';

/// Reads the wallpaper palette of the phone; `null` before Android 12.
typedef WallpaperLoader = Future<WallpaperPalette?> Function();

/// The wallpaper palette from the system, or `null` when there is none or
/// it cannot be read: the theme then stays plum.
Future<WallpaperPalette?> loadWallpaperPalette() async {
  try {
    final system = await DynamicColorPlugin.getCorePalette();
    if (system == null) return null;

    return WallpaperPalette(
      primary: system.primary,
      secondary: system.secondary,
      tertiary: system.tertiary,
      neutral: system.neutral,
      neutralVariant: system.neutralVariant,
    );
  } on Object catch (error) {
    debugPrint('Wallpaper colors are not available: $error');

    return null;
  }
}

/// Makes the wallpaper palette of the phone available to the settings,
/// whether «Цвета обоев» is on or not.
class WallpaperScope extends InheritedWidget {
  const new({required this.palette, required super.child, super.key});

  /// `null` before Android 12.
  final WallpaperPalette? palette;

  static WallpaperPalette? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WallpaperScope>()?.palette;

  @override
  bool updateShouldNotify(WallpaperScope oldWidget) =>
      palette != oldWidget.palette;
}
