import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/widgets/grade_buttons.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/session/card_answer.dart';
import 'package:rec_po_rec/features/session/swipe_labels.dart';

/// What can be done with the card on screen now. In learning and review a
/// closed card has one button, «Показать ответ» (none under the options,
/// which open the card themselves); an open one has the two grades, with
/// «не знаю» framed after a wrong answer. On selection «Уже знаю» is locked
/// on a closed false friend, and a refused swipe says why.
class CardGrades extends StatelessWidget {
  const new({
    required this.card,
    required this.answer,
    required this.labels,
    required this.onGrade,
    required this.onReveal,
    super.key,
  });

  final SessionCard card;

  final CardAnswer answer;

  final SwipeLabels labels;

  /// A button was pressed: grade as a swipe to that side does.
  final ValueChanged<SwipeSide> onGrade;

  /// «Показать ответ».
  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    if (card.phase != LearningPhase.selection && !answer.revealed) {
      return answer.isChoosing
          ? const SizedBox.shrink()
          : _RevealButton(onPressed: onReveal);
    }

    return GradeButtons(
      leftLabel: labels.left,
      rightLabel: labels.right,
      inverted: labels.inverted,
      onPressed: onGrade,
      mode: _mode(),
      caption: answer.blocked && !answer.revealed
          ? 'Сначала откройте перевод — потом «${labels.know}»'
          : null,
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
}

class _RevealButton extends StatelessWidget {
  const new({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(GradeButtons.height),
        shape: const StadiumBorder(),
      ),
      child: const Text('Показать ответ'),
    );
  }
}
