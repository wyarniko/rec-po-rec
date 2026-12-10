import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/domain/learning/daily_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/home/home_stage.dart';
import 'package:rec_po_rec/features/home/review_outlook.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

/// What the «Учить» tab offers today: words due for review, words still
/// being memorized, new words, form cards (ADR 0004) and the daily goal.
///
/// «Начать занятие» starts the mixed session: review first, then the words
/// being memorized, then a portion of new words
/// (`docs/product/learning.md`, «Принято по умолчанию», 3). The plan never
/// offers a session that would open empty.
@immutable
class HomePlan {
  const new({
    required this.review,
    required this.newWords,
    required this.progress,
    this.learningWords = 0,
    this.forms = 0,
    this.firstDay = false,
  });

  factory fromStore(AppStore store) {
    final forms = store.formDeck();

    return HomePlan(
      review: ReviewOutlook.fromStore(store),
      newWords: store.newCandidates().length,
      progress: store.dailyProgress(),
      learningWords: _learningWordCount(store),
      forms: forms.due.length + forms.toLearn.length,
      firstDay: _isFirstDay(store),
    );
  }

  /// Words due for review now and the next wave.
  final ReviewOutlook review;

  /// New words left in the selected categories.
  final int newWords;

  /// Today's progress toward the daily goal.
  final DailyProgress progress;

  /// Words taken to learn and not memorized yet; a session of new words
  /// takes them first.
  final int learningWords;

  /// Form cards the session takes: due for review and to learn. They are
  /// not words and stay out of the daily goal.
  final int forms;

  /// Nothing has been studied yet.
  final bool firstDay;

  /// Words due for review now.
  int get dueWords => review.dueWords;

  HomeStage get stage {
    if (firstDay) return HomeStage.firstDay;

    return hasWork ? HomeStage.today : HomeStage.done;
  }

  /// New words today's session takes: all the words left to the goal in
  /// one portion, none once it is reached.
  int get freshWords =>
      progress.targetReached ? 0 : min(newWords, progress.portionSize);

  /// «Начать занятие» has something to show.
  bool get hasWork =>
      dueWords > 0 || learningWords > 0 || freshWords > 0 || forms > 0;

  /// A session of new words has something to show.
  bool get hasNewWords => newWords > 0 || learningWords > 0;

  /// «Только повторение» and «Только новые» are offered when both parts of
  /// the session have words.
  bool get offersParts => dueWords > 0 && hasNewWords;

  /// Words of «Ещё 5 новых слов» once the goal is reached; 0 when the
  /// selected categories have no new words left.
  int get extraWords => min(newWords, DailyProgress.extraPortionSize);

  /// «18 слов на повторение, затем 5 новых»: the parts of the session in
  /// the order it shows them, and the form cards last.
  String get headline {
    final parts = [
      if (dueWords > 0) '${wordsText(dueWords)} на повторение',
      if (learningWords > 0) '${wordsText(learningWords)} на заучивание',
    ];
    if (freshWords > 0) parts.add(_freshText(leading: parts.isEmpty));
    if (forms > 0) parts.add(countText(forms, 'форма', 'формы', 'форм'));
    if (parts.length < 2) return parts.join();

    return '${parts.first}, затем ${parts.skip(1).join(' и ')}';
  }

  /// «5 новых слов» at the start, «5 новых» after other parts.
  String _freshText({required bool leading}) {
    final fresh = freshWords;

    return leading
        ? countText(fresh, 'новое слово', 'новых слова', 'новых слов')
        : '$fresh ${plural(fresh, 'новое', 'новых', 'новых')}';
  }

  static bool _isFirstDay(AppStore store) =>
      store.log.isEmpty &&
      store.progress.values.every(
        (card) => card.state == LearningState.newWord,
      );

  /// Words of the dictionary with a card still learning, as a session of
  /// new words counts them.
  static int _learningWordCount(AppStore store) {
    final ids = {for (final word in store.catalog.words) word.id};

    return {
      for (final card in store.progress.values)
        if (card.state == LearningState.learning &&
            ids.contains(card.key.wordId))
          card.key.wordId,
    }.length;
  }
}
