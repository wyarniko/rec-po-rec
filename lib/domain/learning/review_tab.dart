import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/learning/card_queue.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';

/// State of the «Повторение» tab of a session. Used by `SessionEngine`;
/// every transition returns a new tab.
///
/// «Не вспомнил» sends a card to the end of the queue: it stays in the
/// session until recalled. Only the first answer of a card in a session
/// changes its schedule; later answers are logged but leave it as is.
@immutable
class ReviewTab {
  const new({required this.queue, this.retried = const {}, this.recalled = 0});

  /// Cards still to review in this session.
  final CardQueue queue;

  /// Cards answered «не вспомнил» in this session.
  final Set<CardKey> retried;

  /// Word cards recalled in this session: «повторено N слов». Form cards
  /// do not count.
  final int recalled;

  /// The card shown, or `null` when there is nothing to review.
  CardKey? get current => queue.next;

  /// Whether [card] was already answered «не вспомнил» in this session.
  bool isRetry(CardKey card) => retried.contains(card);

  /// «Вспомнил»: [card] leaves the session.
  ReviewTab afterRecalled(CardKey card) => ReviewTab(
    queue: queue.remove(card),
    retried: retried,
    recalled: card.isForm ? recalled : recalled + 1,
  );

  /// «Не вспомнил»: [card] goes to the end of the queue.
  ReviewTab afterForgot(CardKey card) => ReviewTab(
    queue: queue.sendBack(card),
    retried: {...retried, card},
    recalled: recalled,
  );
}
