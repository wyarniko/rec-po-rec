import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// Icon of a word state, so the state is never told by color alone: an
/// empty circle, a check mark, a half circle, a circular arrow, a star.
IconData wordStateIcon(LearningState state) => switch (state) {
  LearningState.newWord => Icons.circle_outlined,
  LearningState.familiar => Icons.check,
  LearningState.learning => Icons.contrast,
  LearningState.reviewing => Icons.replay,
  LearningState.mastered => Icons.star_outline,
};
