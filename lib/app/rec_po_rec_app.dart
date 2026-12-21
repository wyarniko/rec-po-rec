import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/app/wallpaper_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/theme/wallpaper_palette.dart';
import 'package:rec_po_rec/features/shell/app_shell.dart';

/// Root widget of the app.
///
/// The themes are built again only when the colors change: with
/// «Цвета обоев» turned on or off, or after the wallpaper was changed while
/// the app was in the background.
class RecPoRecApp extends StatefulWidget {
  const new({
    required this.store,
    required this.speech,
    this.wallpaper,
    this.loadWallpaper = loadWallpaperPalette,
    super.key,
  });

  /// Name shown in the task switcher and on the home screen.
  static const title = 'Reč po reč';

  final AppStore store;

  final SpeechService speech;

  /// The wallpaper palette read before the first frame.
  final WallpaperPalette? wallpaper;

  /// Reads the palette again when the app comes back to the foreground.
  final WallpaperLoader loadWallpaper;

  @override
  State<RecPoRecApp> createState() => _RecPoRecAppState();
}

class _RecPoRecAppState extends State<RecPoRecApp> with WidgetsBindingObserver {
  late WallpaperPalette? _wallpaper = widget.wallpaper;

  /// The palette the themes were built from; `null` for plum.
  WallpaperPalette? _applied;

  late ThemeData _light;

  late ThemeData _dark;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.store.addListener(_updateThemes);
    _buildThemes();
  }

  @override
  void dispose() {
    widget.store.removeListener(_updateThemes);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_reloadWallpaper());
  }

  Future<void> _reloadWallpaper() async {
    final wallpaper = await widget.loadWallpaper();
    if (!mounted || wallpaper == _wallpaper) return;
    setState(() => _wallpaper = wallpaper);
    _updateThemes();
  }

  /// The palette the themes should be built from; `null` for plum.
  WallpaperPalette? get _wanted =>
      widget.store.settings.wallpaperColors ? _wallpaper : null;

  void _updateThemes() {
    if (_wanted != _applied) setState(_buildThemes);
  }

  void _buildThemes() {
    final wanted = _wanted;
    _applied = wanted;
    _light = AppTheme.of(Brightness.light, wallpaper: wanted);
    _dark = AppTheme.of(Brightness.dark, wallpaper: wanted);
  }

  @override
  Widget build(BuildContext context) {
    return AppStoreScope(
      store: widget.store,
      child: SpeechScope(
        speech: widget.speech,
        child: WallpaperScope(
          palette: _wallpaper,
          child: MaterialApp(
            title: RecPoRecApp.title,
            theme: _light,
            darkTheme: _dark,
            debugShowCheckedModeBanner: false,
            // Glass on one screen shares one read of the backdrop.
            builder: (context, child) =>
                BackdropGroup(child: child ?? const SizedBox.shrink()),
            // The interface is Russian only (docs/product/overview.md).
            locale: const Locale('ru'),
            supportedLocales: const [Locale('ru')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            home: const AppShell(),
          ),
        ),
      ),
    );
  }
}
