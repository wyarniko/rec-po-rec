import 'package:flutter/foundation.dart';
import 'package:material_color_utilities/material_color_utilities.dart';

/// The tonal palettes Android 12 and newer derive from the wallpaper:
/// «Цвета обоев» (ADR 0005, decision 6). Two palettes are equal when they
/// give the same colors.
@immutable
class WallpaperPalette {
  const new({
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.neutral,
    required this.neutralVariant,
  });

  /// The accent hue.
  final TonalPalette primary;

  final TonalPalette secondary;

  final TonalPalette tertiary;

  /// Surfaces: grey with a touch of the accent hue.
  final TonalPalette neutral;

  final TonalPalette neutralVariant;

  List<TonalPalette> get _all => [
    primary,
    secondary,
    tertiary,
    neutral,
    neutralVariant,
  ];

  @override
  bool operator ==(Object other) =>
      other is WallpaperPalette && listEquals(_all, other._all);

  @override
  int get hashCode => Object.hashAll(_all);
}
