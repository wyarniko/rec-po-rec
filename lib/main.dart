import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/ready_speech.dart';
import 'package:rec_po_rec/app/rec_po_rec_app.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/app/system_speech_service.dart';
import 'package:rec_po_rec/app/wallpaper_scope.dart';
import 'package:rec_po_rec/data/app_services_factory.dart';
import 'package:rec_po_rec/features/settings/font_licenses.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  // The wallpaper palette is read before the first frame, so a theme with
  // «Цвета обоев» does not start plum.
  final (services, wallpaper) = await (
    openAppServices(),
    loadWallpaperPalette(),
  ).wait;
  final store = AppStore(services);
  final speech = SystemSpeechService(readySpeech: ReadySpeech());
  runApp(RecPoRecApp(store: store, speech: speech, wallpaper: wallpaper));
  // Data and voices load after the first frame; the shell waits for them.
  // Voices are looked for once the saved speech engine is known.
  await store.load();
  _followSpeechSettings(store, speech);
  await speech.init();
}

/// Applies the speech settings of [store] to [speech] now and on change.
void _followSpeechSettings(AppStore store, SpeechService speech) {
  void apply() => unawaited(
    speech.configure(
      engine: store.settings.speechEngine,
      russianVoiceFallback: store.settings.russianVoiceFallback,
    ),
  );

  apply();
  store.addListener(apply);
}
