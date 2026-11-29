import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/widgets/grade_buttons.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/session/card_answer.dart';
import 'package:rec_po_rec/features/session/swipe_labels.dart';

/// The grade buttons of the card on screen, by its phase and answer:
/// inactive in learning and review until the card is open («Сначала
/// ответьте — потом оцените»), «Уже знаю» locked on a closed false friend
/// (the line under it changes after a refused swipe), «не знаю» framed
/// after a wrong answer.
class CardGrades extends StatelessWidget {
  const new({
    required this.card,
    required this.answer,
    required this.labels,
    required this.onGrade,
    super.key,
  });

  final SessionCard card;

  final CardAnswer answer;

  final SwipeLabels labels;

  /// A button was pressed: grade as a swipe to that side does.
  final ValueChanged<SwipeSide> onGrade;

  @override
  Widget build(BuildContext context) {
    final gradable = card.phase == LearningPhase.selection || answer.revealed;
    final mode = _mode();

    return GradeButtons(
      leftLabel: labels.left,
      rightLabel: labels.right,
      inverted: labels.inverted,
      onPressed: gradable ? onGrade : null,
      mode: mode,
      caption: _caption(mode, gradable: gradable),
    );
  }

  GradeButtonsMode _mode() {
    if (!answer.revealed) {
      return card.requiresRevealBeforeKnown
          ? GradeButtonsMode.lockKnow
          : GradeButtonsMode.normal;
    }
    final advised = card.phase != LearningPhase.selection && answer.isWrong;

    return advised ? GradeButtonsMode.adviseDontKnow : GradeButtonsMode.normal;
  }

  String _caption(GradeButtonsMode mode, {required bool gradable}) {
    if (mode == GradeButtonsMode.lockKnow) {
      // After a refused swipe the line changes, so it is noticed and heard.
      return answer.blocked
          ? 'Сначала откройте перевод — потом «${labels.know}»'
          : '«${labels.know}» откроется после перевода';
    }
    if (!gradable) return 'Сначала ответьте — потом оцените';

    return mode == GradeButtonsMode.adviseDontKnow
        ? 'Ответ неверный — советуем «${labels.dontKnow}»'
        : 'или смахните карточку';
  }
}
