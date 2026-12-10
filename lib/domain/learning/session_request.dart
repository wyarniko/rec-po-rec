import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/learning/form_deck.dart';
import 'package:rec_po_rec/domain/learning/session_config.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// Everything a `SessionEngine` is built from.
@immutable
class SessionRequest {
  const new({
    required this.mode,
    required this.settings,
    this.newCandidates = const [],
    this.dueCards = const [],
    this.words = const {},
    this.progress = const {},
    this.forms = const FormDeck(),
    this.random,
    this.config = const SessionConfig(),
  });

  final SessionMode mode;

  /// Directions, the selection language and the mastery threshold.
  final AppSettings settings;

  /// New words for selection, already limited to the chosen categories
  /// and ordered by frequency. Ignored in [SessionMode.review].
  final List<Word> newCandidates;

  /// Cards whose review is due, for example from `dueForReview`, already
  /// limited by category. Reviewed in the given order. Ignored in
  /// [SessionMode.newWords].
  final List<CardProgress> dueCards;

  /// Words by id: the words of [dueCards] and of cards still learning from
  /// earlier sessions. Cards of words missing here are left out.
  final Map<String, Word> words;

  /// Current progress of the word cards; a missing card is new. Cards still
  /// learning are learned first in the «Новые слова» tab.
  final Map<CardKey, CardProgress> progress;

  /// Form cards (ADR 0004): [FormDeck.toLearn] are learned in «Новые
  /// слова» after the words still learning, without selection;
  /// [FormDeck.due] join [dueCards] by due time. Left out like [dueCards]
  /// and [newCandidates] by the mode.
  final FormDeck forms;

  /// Draws the language of each word on selection when it is «случайно».
  final Random? random;

  final SessionConfig config;
}
