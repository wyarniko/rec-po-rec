import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/rec_po_rec_app.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/data/app_services_factory.dart';
import 'package:rec_po_rec/features/settings/font_licenses.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();
  final services = await openAppServices();
  final store = AppStore(services);
  final speech = SystemSpeechService();
  runApp(RecPoRecApp(store: store, speech: speech));
  // Data and voices load after the first frame; the shell waits for them.
  unawaited(store.load());
  unawaited(speech.init());
}
