import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';

/// What undoing the last swipe takes back in storage.
///
/// Every card the swipe answered is listed, changed or not, so the caller
/// can drop the swipe's log entries together with the cards and put the
/// earlier progress back:
///
/// ```dart
/// await progress.remove(undo.cards, logSince: undo.logSince);
/// await progress.save(undo.restore);
/// ```
@immutable
class UndoResult {
  const new({this.restore = const [], this.remove = const [], this.logSince});

  /// Cards to save back with the progress they had before the swipe.
  final List<CardProgress> restore;

  /// Cards that were new before the swipe: their stored progress goes.
  final List<CardKey> remove;

  /// Time of the undone swipe: log entries at or after it are its own.
  /// `null` when it wrote none («показать позже»).
  final DateTime? logSince;

  /// Keys of all cards the undone swipe answered.
  List<CardKey> get cards => [for (final card in restore) card.key, ...remove];
}
