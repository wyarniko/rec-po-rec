import 'package:rec_po_rec/domain/model/learning.dart';

/// Names of word states as in `CONTEXT.md`.
extension LearningStateLabel on LearningState {
  static const Map<LearningState, String> _labels = {
    LearningState.newWord: 'Новое',
    LearningState.familiar: 'Знакомое',
    LearningState.learning: 'Заучивается',
    LearningState.reviewing: 'На повторении',
    LearningState.mastered: 'Освоено',
  };

  String get label => _labels[this]!;
}
