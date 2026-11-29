import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/app/speech_engine.dart';

/// The engine that speaks Serbian text and whether it reads with its
/// Russian voice because no engine has a Serbian one.
@immutable
class SpeechChoice {
  const new(this.engine, {this.russianVoice = false});

  final SpeechEngine engine;

  final bool russianVoice;

  /// Picks from [engines], the default one first: the [preferred] engine if
  /// it has a Serbian voice, else the first engine with one. Without a
  /// Serbian voice anywhere and with [russianVoiceFallback], an engine with
  /// a Russian voice is picked the same way.
  static SpeechChoice? pick(
    List<SpeechEngine> engines, {
    String? preferred,
    bool russianVoiceFallback = false,
  }) {
    final serbian = _pick(
      engines.where((engine) => engine.hasSerbian),
      preferred,
    );
    if (serbian != null) return SpeechChoice(serbian);
    if (!russianVoiceFallback) return null;
    final russian = _pick(
      engines.where((engine) => engine.hasRussian),
      preferred,
    );

    return russian == null ? null : SpeechChoice(russian, russianVoice: true);
  }

  static SpeechEngine? _pick(Iterable<SpeechEngine> engines, String? name) =>
      engines.where((engine) => engine.name == name).firstOrNull ??
      engines.firstOrNull;
}
