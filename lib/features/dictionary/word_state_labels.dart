import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// Names, icons and meanings of the word states from `CONTEXT.md`. A state
/// is always shown with its icon, never by color alone (UX audit, D4).
abstract final class WordStateLabels {
  static const Map<LearningState, String> names = {
    LearningState.newWord: 'Новое',
    LearningState.familiar: 'Знакомое',
    LearningState.learning: 'Заучивается',
    LearningState.reviewing: 'На повторении',
    LearningState.mastered: 'Освоено',
  };

  /// An empty circle for a new word, a check for a familiar one, a half
  /// circle while learning, a circular arrow on review, a star when
  /// mastered.
  static const Map<LearningState, IconData> icons = {
    LearningState.newWord: Icons.circle_outlined,
    LearningState.familiar: Icons.check,
    LearningState.learning: Icons.contrast,
    LearningState.reviewing: Icons.replay,
    LearningState.mastered: Icons.star_outline,
  };

  /// One line under the state on the word card; the line of a word on
  /// review is the time of its next review instead.
  static const Map<LearningState, String> descriptions = {
    LearningState.newWord: 'Ещё не отбиралось',
    LearningState.familiar: 'Уже знаете, на повторение не приходит',
    LearningState.learning: 'Отобрано, но ещё не запомнено',
    LearningState.reviewing: 'Приходит на повторение по интервалам',
    LearningState.mastered: 'На повторение больше не приходит',
  };

  static String of(LearningState state) => names[state]!;

  static IconData iconOf(LearningState state) => icons[state]!;
}
