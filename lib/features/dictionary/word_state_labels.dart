import 'package:rec_po_rec/domain/model/learning.dart';

/// Names of the word states from `CONTEXT.md` and what each one means for
/// the person.
abstract final class WordStateLabels {
  static const Map<LearningState, String> names = {
    LearningState.newWord: 'Новое',
    LearningState.familiar: 'Знакомое',
    LearningState.learning: 'Заучивается',
    LearningState.reviewing: 'На повторении',
    LearningState.mastered: 'Освоено',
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
}
