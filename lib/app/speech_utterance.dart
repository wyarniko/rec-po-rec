import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/app/speech_voice.dart';

/// What the engine is asked to say and how: the text as it goes to the
/// engine and everything that changes its sound. Utterances with the same
/// [key] sound the same, so one sound file serves them all.
@immutable
class SpeechUtterance {
  const new({
    required this.engine,
    required this.text,
    required this.rate,
    this.voice,
    this.language,
    this.russianVoice = false,
  });

  /// FNV-1a, 64 bits: the offset basis is built from halves, since a
  /// literal this large is rounded on the web.
  static const int _fnvOffset = 0xcbf29ce4 << 32 | 0x84222325;

  static const _fnvPrime = 0x100000001b3;

  /// Changes when the way the key is made changes.
  static const _keyVersion = 'v1';

  /// Android package of the engine.
  final String engine;

  /// Text for the engine: Serbian Cyrillic, or spelled for a Russian voice.
  final String text;

  /// Speech rate, 0.0–1.0.
  final double rate;

  /// The voice that speaks; `null` when the engine picks one for
  /// [language].
  final SpeechVoice? voice;

  /// Language tag the engine speaks when no [voice] is set.
  final String? language;

  /// A Russian voice reads the Serbian text.
  final bool russianVoice;

  /// A name for the sound file: 16 hex digits of a hash of everything that
  /// changes the sound.
  String get key {
    var hash = _fnvOffset;
    for (final byte in utf8.encode(jsonEncode(_fields))) {
      hash = (hash ^ byte) * _fnvPrime;
    }

    return _hex(hash >>> 32) + _hex(hash & 0xffffffff);
  }

  List<Object?> get _fields => [
    _keyVersion,
    engine,
    voice?.name,
    voice?.locale,
    language,
    rate,
    russianVoice,
    text,
  ];

  @override
  bool operator ==(Object other) =>
      other is SpeechUtterance && listEquals(other._fields, _fields);

  @override
  int get hashCode => Object.hashAll(_fields);

  @override
  String toString() => 'SpeechUtterance($_fields)';

  static String _hex(int half) => half.toRadixString(16).padLeft(8, '0');
}
