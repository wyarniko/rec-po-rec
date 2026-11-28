import 'package:flutter/material.dart';

/// App themes. The only file where raw colors may be written: everything
/// else takes colors from the theme (see the `no_hardcoded_colors` lint).
abstract final class AppTheme {
  /// Plum accent that the whole color scheme is derived from.
  static const _seed = Color(0xFF6B2D5C);

  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: _seed,
        brightness: brightness,
      ),
    );
  }
}
