import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/session/card_label.dart';
import 'package:rec_po_rec/features/session/card_menu_button.dart';
import 'package:rec_po_rec/features/session/review_label.dart';
import 'package:rec_po_rec/features/session/session_controller.dart';

/// «2-й раз · прошло 3 ч» on review and the card menu.
class PromptHeader extends StatelessWidget {
  const new({required this.card, required this.controller, super.key});

  final SessionCard card;

  final SessionController controller;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: card.phase == LearningPhase.review
                ? CardLabel(
                    reviewLabel(
                      card.reviewNumber,
                      now: controller.store.now(),
                      lastAnsweredAt: controller.lastAnsweredAt,
                    ),
                    state: LearningState.reviewing,
                    icon: Icons.replay,
                  )
                : const SizedBox.shrink(),
          ),
        ),
        CardMenuButton(word: card.word),
      ],
    );
  }
}
