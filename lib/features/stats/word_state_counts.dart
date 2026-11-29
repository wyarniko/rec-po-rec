import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// How many words of the dictionary are in each state, over the directions
/// enabled in the settings. Hidden words are not counted.
@immutable
class WordStateCounts {
  const new(this._counts);

  factory fromStore(AppStore store) {
    final counts = {for (final state in LearningState.values) state: 0};
    for (final word in store.catalog.words) {
      final state = store.stateOf(word.id);
      counts[state] = counts[state]! + 1;
    }

    return WordStateCounts(Map.unmodifiable(counts));
  }

  final Map<LearningState, int> _counts;

  int operator [](LearningState state) => _counts[state] ?? 0;

  int get total => _counts.values.fold(0, (sum, count) => sum + count);
}
