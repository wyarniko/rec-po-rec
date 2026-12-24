import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:rec_po_rec/features/session/answer_input.dart';
import 'package:rec_po_rec/features/session/card_cover.dart';
import 'package:rec_po_rec/features/session/card_scroll_body.dart';
import 'package:rec_po_rec/features/session/card_task.dart';
import 'package:rec_po_rec/features/session/choice_list.dart';
import 'package:rec_po_rec/features/session/form_hint_line.dart';
import 'package:rec_po_rec/features/session/form_sentence_text.dart';
import 'package:rec_po_rec/features/session/prompt_menu.dart';
import 'package:rec_po_rec/features/session/session_controller.dart';
import 'package:rec_po_rec/features/session/typing_card_body.dart';

/// A closed form card (ADR 0004, decision 1): the sentence with a gap in
/// place of the form, its translation, the word as the hint and the way
/// to answer in use.
class FormPromptCard extends StatelessWidget {
  const new({
    required this.controller,
    required this.input,
    required this.onHint,
    super.key,
  });

  /// Above the sentence; while typing, the empty field says it.
  static const _task = 'Вставьте форму';

  final SessionController controller;

  /// Text of the answer field, shared with the special letters above the
  /// keyboard.
  final TextEditingController input;

  final VoidCallback onHint;

  @override
  Widget build(BuildContext context) {
    final card = controller.card;
    final sentence = card?.formSentence;
    if (card == null || sentence == null) return const SizedBox.shrink();

    final face = _Face(card: card, sentence: sentence);
    final menu = PromptMenu(word: card.word, controller: controller);
    if (controller.answer.isTyping) {
      return TypingCardBody(
        cover: CardCover(caption: face, menu: menu),
        input: _input(),
      );
    }

    return CardScrollBody(
      children: [
        menu,
        Column(spacing: 12, children: [const CardTask(_task), face]),
        if (controller.answer.isChoosing)
          FormChoiceList(
            forms: controller.answer.formOptions,
            script: AppStoreScope.read(context).settings.script,
            onChosen: controller.chooseForm,
          )
        else
          const SizedBox.shrink(),
      ],
    );
  }

  AnswerInput _input() => AnswerInput(
    controller: input,
    task: _task,
    target: controller.target,
    wrongAttempts: controller.answer.wrongAttempts,
    onSubmit: controller.submitTyped,
    onHint: onHint,
    onReveal: controller.reveal,
  );
}

/// The sentence with the gap, its translation and the word.
class _Face extends StatelessWidget {
  const new({required this.card, required this.sentence});

  final SessionCard card;

  final FormSentence sentence;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final script = AppStoreScope.read(context).settings.script;
    final muted = theme.colorScheme.onSurfaceVariant;

    return Column(
      spacing: 12,
      children: [
        FormSentenceText(sentence: sentence, script: script, gap: true),
        Text(
          sentence.russian,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(color: muted),
        ),
        FormHintLine(word: card.word, script: script),
      ],
    );
  }
}
