import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/browse/browse_side.dart';

/// What «Пролистать» shows (`docs/product/learning.md`, «Режим
/// „Пролистать“»): words of which states and categories, which side first,
/// whether the other side is open at once and whether a word is spoken
/// when shown. Kept for one run, not saved.
@immutable
class BrowseOptions {
  const new({
    required this.states,
    required this.categoryIds,
    this.firstSide = BrowseSide.serbian,
    this.revealImmediately = false,
    this.autoSpeak = false,
  });

  /// The speech setting with [states] and [categoryIds]; by default every
  /// state and the categories chosen for study.
  factory defaults(
    AppSettings settings, {
    Set<LearningState>? states,
    Set<String>? categoryIds,
  }) => BrowseOptions(
    states: states ?? LearningState.values.toSet(),
    categoryIds: categoryIds ?? settings.selectedCategoryIds,
    autoSpeak: settings.autoSpeak,
  );

  final Set<LearningState> states;

  final Set<String> categoryIds;

  final BrowseSide firstSide;

  final bool revealImmediately;

  final bool autoSpeak;

  BrowseOptions copyWith({
    Set<LearningState>? states,
    Set<String>? categoryIds,
    BrowseSide? firstSide,
    bool? revealImmediately,
    bool? autoSpeak,
  }) => BrowseOptions(
    states: states ?? this.states,
    categoryIds: categoryIds ?? this.categoryIds,
    firstSide: firstSide ?? this.firstSide,
    revealImmediately: revealImmediately ?? this.revealImmediately,
    autoSpeak: autoSpeak ?? this.autoSpeak,
  );

  /// Words of [categoryIds] in one of [states], in dictionary order.
  List<Word> wordsFrom(AppStore store) => [
    for (final word in store.catalog.words)
      if (word.categoryIds.any(categoryIds.contains) &&
          states.contains(store.stateOf(word.id)))
        word,
  ];
}
