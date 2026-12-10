import 'dart:math';

import 'package:rec_po_rec/domain/learning/form_deck.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/learning/session_config.dart';
import 'package:rec_po_rec/domain/learning/session_engine.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/learning/session_request.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/word.dart';

import 'learning_fixtures.dart';

/// A session over [candidates] and [due] cards; [words] look up the words
/// of due and learning cards.
SessionEngine session({
  SessionMode mode = SessionMode.newWords,
  List<Word> candidates = const [],
  List<CardProgress> due = const [],
  Iterable<Word> words = const [],
  Map<CardKey, CardProgress> progress = const {},
  FormDeck forms = const FormDeck(),
  AppSettings settings = const AppSettings(),
  SessionConfig config = const SessionConfig(),
  Random? random,
}) {
  return SessionEngine(
    SessionRequest(
      mode: mode,
      settings: settings,
      newCandidates: candidates,
      dueCards: due,
      words: {for (final word in words) word.id: word},
      progress: progress,
      forms: forms,
      random: random,
      config: config,
    ),
  );
}

/// Answers the active tab with [knew] until it has no card (at most
/// [limit] answers), returning the cards shown.
List<SessionCard> answerAll(
  SessionEngine engine, {
  required bool knew,
  DateTime? at,
  int limit = 100,
}) {
  final shown = <SessionCard>[];
  while (engine.current != null && shown.length < limit) {
    shown.add(engine.current!);
    engine.answer(knew: knew, now: at ?? t0);
  }

  return shown;
}

/// Answers [count] cards of the active tab with [knew].
void answerTimes(
  SessionEngine engine,
  int count, {
  required bool knew,
  DateTime? at,
}) {
  for (var i = 0; i < count; i++) {
    engine.answer(knew: knew, now: at ?? t0);
  }
}

List<String> wordIds(Iterable<SessionCard> cards) => [
  for (final card in cards) card.word.id,
];
