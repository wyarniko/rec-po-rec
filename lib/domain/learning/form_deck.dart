import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/learning/local_day.dart';
import 'package:rec_po_rec/domain/model/answer_log_entry.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/form_card.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// The form cards a session works with (ADR 0004, decisions 3–5): those
/// due for review, those learning and today's new ones. An empty deck when
/// the form drills are off.
@immutable
class FormDeck {
  const new({
    this.toLearn = const [],
    this.due = const [],
    this.cards = const {},
    this.progress = const {},
  });

  /// The deck of [cards], the form cards of open words in the order new
  /// ones are learned: by word frequency, then in table order.
  ///
  /// Cards learning since earlier come to learning first, then up to
  /// [newLeft] new ones; cards on review whose time came by [now] come to
  /// review, the longest waiting first. Mastered cards are done.
  factory build({
    required Iterable<FormCard> cards,
    required Map<CardKey, CardProgress> progress,
    required int newLeft,
    required DateTime now,
  }) {
    final all = cards.toList();
    final stateOf = <CardKey, LearningState>{
      for (final card in all)
        card.key: progress[card.key]?.state ?? LearningState.newWord,
    };
    bool inState(FormCard card, LearningState state) =>
        stateOf[card.key] == state;

    return FormDeck(
      toLearn: [
        ...all.where((card) => inState(card, LearningState.learning)),
        ...all
            .where((card) => inState(card, LearningState.newWord))
            .take(max(0, newLeft)),
      ],
      due: _due(all, progress, now),
      cards: {for (final card in all) card.key: card},
      progress: {for (final card in all) card.key: ?progress[card.key]},
    );
  }

  /// Form cards started today, from the [log]: each first answer of a new
  /// form card counts against «новых форм в день».
  static int newToday(Iterable<AnswerLogEntry> log, DateTime now) {
    final dayStart = startOfLocalDay(now);
    final nextDayStart = startOfLocalDay(now, plusDays: 1);

    return {
      for (final entry in log)
        if (entry.card.isForm &&
            entry.stateBefore == LearningState.newWord &&
            !entry.at.isBefore(dayStart) &&
            entry.at.isBefore(nextDayStart))
          entry.card,
    }.length;
  }

  /// Cards to learn in «Новые слова», in order.
  final List<FormCard> toLearn;

  /// Cards due for review, the longest waiting first.
  final List<CardProgress> due;

  /// Every card of the deck by key, those not due yet included.
  final Map<CardKey, FormCard> cards;

  /// Stored progress of the deck's cards.
  final Map<CardKey, CardProgress> progress;

  bool get isEmpty => toLearn.isEmpty && due.isEmpty;

  static List<CardProgress> _due(
    List<FormCard> cards,
    Map<CardKey, CardProgress> progress,
    DateTime now,
  ) {
    final due = [
      for (final card in cards)
        if (progress[card.key] case final stored?
            when stored.state == LearningState.reviewing &&
                stored.dueAt != null &&
                !stored.dueAt!.isAfter(now))
          stored,
    ];

    return due..sort((first, second) => first.dueAt!.compareTo(second.dueAt!));
  }
}
