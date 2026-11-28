import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// Directions in which the word [wordId] is studied under [mode].
///
/// For [DirectionMode.both] recognition comes first. For
/// [DirectionMode.randomOne] the direction depends only on the word id, so
/// a word keeps its direction from launch to launch.
List<Direction> activeDirections(DirectionMode mode, String wordId) {
  return switch (mode) {
    DirectionMode.recognition => const [Direction.recognition],
    DirectionMode.production => const [Direction.production],
    DirectionMode.both => Direction.values,
    DirectionMode.randomOne => [_stableDirection(wordId)],
  };
}

/// Directions enabled in [settings] for the word [wordId]: those of
/// learning and those of review, in [Direction.values] order.
///
/// The state of a word in lists and statistics is derived from the cards of
/// these directions (see `wordStateOf`).
List<Direction> enabledDirections(AppSettings settings, String wordId) {
  final enabled = {
    ...activeDirections(settings.learningDirection, wordId),
    ...activeDirections(settings.reviewDirection, wordId),
  };

  return [
    for (final direction in Direction.values)
      if (enabled.contains(direction)) direction,
  ];
}

/// FNV-1a over the UTF-16 code units: unlike [String.hashCode] it is the
/// same on every run and every Dart version.
Direction _stableDirection(String wordId) {
  const offsetBasis = 0x811c9dc5;
  const prime = 0x01000193;
  var hash = offsetBasis;
  for (final unit in wordId.codeUnits) {
    hash = ((hash ^ unit) * prime) & 0xffffffff;
  }

  return Direction.values[hash % Direction.values.length];
}
