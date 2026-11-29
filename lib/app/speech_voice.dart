import 'package:flutter/foundation.dart';

/// A text-to-speech voice of the device.
@immutable
class SpeechVoice {
  const new({required this.name, required this.locale});

  static final _separator = RegExp('[-_]');

  final String name;

  /// BCP 47 tag, for example `sr-RS`.
  final String locale;

  /// The language subtag of [locale], lower case.
  String get language => locale.split(_separator).first.toLowerCase();

  /// Serbian, by its two- or three-letter code (`sr`, `srp`).
  bool get isSerbian => language == 'sr' || language == 'srp';
}
