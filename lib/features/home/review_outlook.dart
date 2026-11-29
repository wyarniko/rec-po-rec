import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/domain/learning/due_cards.dart' as due;
import 'package:rec_po_rec/domain/model/card_progress.dart';

/// What review holds for the home screen: words due now and the next wave
/// of words, «ещё N — через …».
///
/// Like [AppStore.dueCards], it counts cards of the review directions
/// from the settings and, unless the settings say to review all, of the
/// selected categories. A word reviewed in both directions counts once.
@immutable
class ReviewOutlook {
  const new({required this.dueWords, this.nextAt, this.nextWords = 0});

  factory fromStore(AppStore store) {
    final now = store.now();
    final upcoming = [
      for (final card in scheduledCards(store))
        if (card.dueAt!.isAfter(now)) card,
    ];
    final nextAt = upcoming.firstOrNull?.dueAt;

    return ReviewOutlook(
      dueWords: _wordCount(store.dueCards()),
      nextAt: nextAt,
      nextWords: nextAt == null
          ? 0
          : _wordCount(
              upcoming.where((card) => card.dueAt!.isBefore(nextAt.add(wave))),
            ),
    );
  }

  /// Words due within this time after the first upcoming one come in one
  /// wave.
  static const wave = Duration(hours: 1);

  /// How far ahead [scheduledCards] looks: beyond any interval.
  static const _horizon = Duration(days: 3650);

  /// Words due for review now.
  final int dueWords;

  /// When the next words come to review; `null` when nothing is scheduled.
  final DateTime? nextAt;

  /// Words of the next wave.
  final int nextWords;

  /// Cards on review that will come to a review session, due ones
  /// included, earliest first.
  static List<CardProgress> scheduledCards(AppStore store) {
    final cards = due.dueForReview(
      store.progress.values,
      store.now().add(_horizon),
      mode: store.settings.reviewDirection,
    );

    return [
      for (final card in cards)
        if (isReviewable(store, card.key.wordId)) card,
    ];
  }

  /// Whether the word comes to review under the category settings.
  static bool isReviewable(AppStore store, String wordId) {
    final settings = store.settings;
    if (settings.reviewAllCategories) return true;
    final word = store.catalog.wordById(wordId);

    return word != null &&
        word.categoryIds.any(settings.selectedCategoryIds.contains);
  }

  static int _wordCount(Iterable<CardProgress> cards) =>
      {for (final card in cards) card.key.wordId}.length;
}
