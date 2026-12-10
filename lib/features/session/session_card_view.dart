import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/session/form_prompt_card.dart';
import 'package:rec_po_rec/features/session/form_revealed_card.dart';
import 'package:rec_po_rec/features/session/prompt_card.dart';
import 'package:rec_po_rec/features/session/revealed_card.dart';
import 'package:rec_po_rec/features/session/selection_card.dart';
import 'package:rec_po_rec/features/session/session_controller.dart';

/// Content of the session card for its phase and answer: the selection
/// card, a closed card with the ways to answer, or the open card; a form
/// card has its own closed and open sides. The heavy parts (examples,
/// forms) are built only for the open card.
class SessionCardView extends StatelessWidget {
  const new({
    required this.controller,
    required this.input,
    required this.onHint,
    super.key,
  });

  final SessionController controller;

  final TextEditingController input;

  final VoidCallback onHint;

  @override
  Widget build(BuildContext context) {
    final card = controller.card;
    if (card == null) return const SizedBox.shrink();
    final answer = controller.answer;
    if (card.phase == LearningPhase.selection) {
      return SelectionCard(
        card: card,
        revealed: answer.revealed,
        onReveal: controller.reveal,
      );
    }
    if (card.form != null) {
      return answer.revealed
          ? FormRevealedCard(card: card, answer: answer)
          : FormPromptCard(
              controller: controller,
              input: input,
              onHint: onHint,
            );
    }
    if (answer.revealed) return RevealedCard(card: card, answer: answer);

    return PromptCard(controller: controller, input: input, onHint: onHint);
  }
}
