import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/wallpaper_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/theme/wallpaper_palette.dart';
import 'package:rec_po_rec/features/settings/change_settings.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';

/// «Оформление»: «Цвета обоев» (ADR 0005, decision 6). Before Android 12
/// there is no wallpaper palette and the switch is off and disabled.
class AppearanceSettings extends StatelessWidget {
  const new({super.key});

  static const title = 'Цвета обоев';

  @override
  Widget build(BuildContext context) {
    final palette = WallpaperScope.of(context);
    final on = AppStoreScope.of(context).settings.wallpaperColors;

    return SettingsSection(
      title: 'Оформление',
      children: [
        SwitchListTile(
          secondary: palette == null ? null : WallpaperSwatch(palette),
          title: const Text(title),
          subtitle: Text(
            palette == null
                ? 'Нужен Android 12 или новее'
                : 'Акцент и свет фона — из обоев телефона',
          ),
          value: on && palette != null,
          onChanged: palette == null
              ? null
              : (on) => changeSettings(
                  context,
                  (old) => old.copyWith(wallpaperColors: on),
                ),
        ),
      ],
    );
  }
}

/// Three overlapping dots in the hues of the wallpaper palette.
class WallpaperSwatch extends StatelessWidget {
  const new(this.palette, {super.key});

  static const double _dot = 22;

  /// How far each next dot is shifted.
  static const double _step = 13;

  final WallpaperPalette palette;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = WallpaperColors(palette, theme.brightness).swatch;
    final ring = theme.colorScheme.surfaceContainerLowest;

    return ExcludeSemantics(
      child: SizedBox(
        width: _dot + _step * (colors.length - 1),
        height: _dot,
        child: Stack(
          children: [
            for (final (index, color) in colors.indexed)
              Positioned(
                left: _step * index,
                child: _Dot(color: color, ring: ring),
              ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const new({required this.color, required this.ring});

  final Color color;

  final Color ring;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: WallpaperSwatch._dot,
      height: WallpaperSwatch._dot,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: ring, width: 2),
      ),
    );
  }
}
