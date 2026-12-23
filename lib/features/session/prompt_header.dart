import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/session/card_menu_button.dart';
import 'package:rec_po_rec/features/session/session_controller.dart';

/// The menu of a closed card in learning and review, with the ways to
/// answer.
class PromptHeader extends StatelessWidget {
  const new({required this.word, required this.controller, super.key});

  final Word word;

  final SessionController controller;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: CardMenuButton(
        word: word,
        mode: controller.answer.mode,
        onMode: controller.chooseMode,
      ),
    );
  }
}
