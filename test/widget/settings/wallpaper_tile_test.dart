import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/rec_po_rec_app.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/app/wallpaper_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/theme/wallpaper_palette.dart';
import 'package:rec_po_rec/features/settings/wallpaper_tile.dart';
import 'package:rec_po_rec/features/shell/app_shell.dart';

import '../shell/shell_test_support.dart';
import 'test_wallpaper.dart';

final Finder _switch = find.widgetWithText(SwitchListTile, WallpaperTile.title);

Future<void> _pumpSettings(
  WidgetTester tester,
  AppStore store,
  WallpaperPalette? palette,
) => pumpScreen(
  tester,
  store,
  WallpaperScope(
    palette: palette,
    child: const Material(child: WallpaperTile()),
  ),
);

/// The accent of the running app.
Color _accent(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(AppShell))).colorScheme.primary;

void main() {
  testWidgets('before Android 12 «Цвета обоев» is off and disabled', (
    tester,
  ) async {
    final store = await testStore();
    await _pumpSettings(tester, store, null);

    expect(find.text('Нужен Android 12 или новее'), findsOneWidget);
    expect(find.byType(WallpaperSwatch), findsNothing);
    await tester.tap(_switch);
    await tester.pump();

    expect(store.settings.wallpaperColors, isFalse);
  });

  testWidgets('«Цвета обоев» is saved and shows the wallpaper hues', (
    tester,
  ) async {
    final store = await testStore();
    await _pumpSettings(tester, store, testWallpaper(260));

    expect(find.byType(WallpaperSwatch), findsOneWidget);
    await tester.tap(_switch);
    await tester.pump();

    expect(store.settings.wallpaperColors, isTrue);
    expect((await store.services.settings.load()).wallpaperColors, isTrue);
  });

  testWidgets('the app takes its accent from the wallpaper when asked', (
    tester,
  ) async {
    final blue = testWallpaper(260);
    final store = await testStore(
      settings: onboarded.copyWith(wallpaperColors: true),
    );
    await tester.pumpWidget(
      RecPoRecApp(
        store: store,
        speech: SilentSpeechService(),
        wallpaper: blue,
        loadWallpaper: () async => blue,
      ),
    );
    await tester.pumpAndSettle();

    expect(_accent(tester), WallpaperColors(blue, Brightness.light).accent);

    await store.updateSettings(store.settings.copyWith(wallpaperColors: false));
    await tester.pumpAndSettle();

    expect(_accent(tester), AppTheme.light.colorScheme.primary);
  });

  testWidgets('a new wallpaper is picked up when the app comes back', (
    tester,
  ) async {
    var wallpaper = testWallpaper(260);
    final store = await testStore(
      settings: onboarded.copyWith(wallpaperColors: true),
    );
    await tester.pumpWidget(
      RecPoRecApp(
        store: store,
        speech: SilentSpeechService(),
        wallpaper: wallpaper,
        loadWallpaper: () async => wallpaper,
      ),
    );
    await tester.pumpAndSettle();

    wallpaper = testWallpaper(140);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(
      _accent(tester),
      WallpaperColors(wallpaper, Brightness.light).accent,
    );
  });
}
