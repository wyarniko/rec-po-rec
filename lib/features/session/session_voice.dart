import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/example.dart';

/// Speaks Serbian text on the session screen with the voice and rate from
/// the settings. Without a Serbian voice the actions are `null`, which
/// hides the speak buttons (`docs/product/dictionary.md`, «Озвучка»).
@immutable
class SessionVoice {
  const new(this._speech, this._settings);

  /// The voice of the screen; the caller rebuilds when voices are found.
  factory of(BuildContext context) => SessionVoice(
    SpeechScope.of(context),
    AppStoreScope.read(context).settings,
  );

  final SpeechService _speech;

  final AppSettings _settings;

  bool get isAvailable => _speech.isAvailable;

  /// «Озвучивать слово сразу при показе».
  bool get speaksAtOnce => isAvailable && _settings.autoSpeak;

  void speak(String latin) => unawaited(
    _speech.speak(
      latin,
      rate: _settings.speechRate,
      voiceName: _settings.voiceName,
    ),
  );

  /// Speaks [latin]; `null` without a voice.
  VoidCallback? action(String latin) => isAvailable ? () => speak(latin) : null;

  /// Cuts short the sound of the card that was on screen, and one that is
  /// still being prepared for it.
  void stop() => unawaited(_speech.stop());

  /// Synthesizes [latin] texts ahead, in order, so that they sound at once
  /// when spoken. Only with «озвучивать сразу»: the engine may cost the
  /// person money.
  void prepare(Iterable<String> latin) {
    if (!speaksAtOnce) return;
    for (final text in latin) {
      unawaited(
        _speech.prepare(
          text,
          rate: _settings.speechRate,
          voiceName: _settings.voiceName,
        ),
      );
    }
  }

  /// Speaks an example; `null` without a voice.
  ValueChanged<Example>? get exampleAction =>
      isAvailable ? (example) => speak(example.serbian) : null;
}
