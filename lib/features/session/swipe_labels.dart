import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// Meanings of the «знаю» and «не знаю» swipes in a phase, placed on the
/// physical sides (`docs/product/learning.md`, «Сессия»): «знаю» is on the
/// left unless the swipes are inverted in the settings.
@immutable
class SwipeLabels {
  const new({
    required this.know,
    required this.dontKnow,
    this.inverted = false,
  });

  factory of(LearningPhase phase, {required bool inverted}) {
    final (know, dontKnow) = switch (phase) {
      LearningPhase.selection => ('Уже знаю', 'Начать учить'),
      LearningPhase.learning => ('Запомнил', 'Показать ещё'),
      LearningPhase.review => ('Вспомнил', 'Не вспомнил'),
    };

    return SwipeLabels(know: know, dontKnow: dontKnow, inverted: inverted);
  }

  /// Meaning of the «знаю» swipe, for example «Запомнил».
  final String know;

  /// Meaning of the «не знаю» swipe, for example «Показать ещё».
  final String dontKnow;

  /// «Знаю» is on the right.
  final bool inverted;

  String get left => inverted ? dontKnow : know;

  String get right => inverted ? know : dontKnow;

  /// What the swipe meaning [knew] did, in a sentence: «начать учить».
  String doneOf({required bool knew}) => (knew ? know : dontKnow).toLowerCase();

  /// Whether a swipe to [side] is the «знаю» one.
  bool knewOn(SwipeSide side) => (side == SwipeSide.left) != inverted;

  /// Side of the swipe with the meaning [knew].
  SwipeSide sideOf({required bool knew}) =>
      sideFor(knew: knew, inverted: inverted);

  /// Side of the swipe with the meaning [knew] when the swipes are
  /// [inverted] or not.
  static SwipeSide sideFor({required bool knew, required bool inverted}) =>
      knew != inverted ? SwipeSide.left : SwipeSide.right;
}
