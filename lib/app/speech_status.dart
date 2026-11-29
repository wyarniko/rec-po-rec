import 'package:flutter/foundation.dart';

/// What the speech is busy with: the Serbian text whose sound is being
/// prepared to be spoken and the text that sounds now. Texts are the Latin
/// ones asked to be spoken.
@immutable
class SpeechStatus {
  const new({this.preparing, this.sounding});

  /// Nothing is being prepared or sounds.
  static const idle = SpeechStatus();

  /// Text whose sound is being synthesized to be spoken; `null` when none.
  /// Synthesis ahead of time does not show here.
  final String? preparing;

  /// Text that sounds now; `null` when none, or when the engine speaks it
  /// by itself and does not tell when it is done.
  final String? sounding;

  @override
  bool operator ==(Object other) =>
      other is SpeechStatus &&
      other.preparing == preparing &&
      other.sounding == sounding;

  @override
  int get hashCode => Object.hash(preparing, sounding);

  @override
  String toString() =>
      'SpeechStatus(preparing: $preparing, sounding: $sounding)';
}
