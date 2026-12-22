import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/widgets/answer_mode_bar.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:rec_po_rec/features/session/answer_input.dart';
import 'package:rec_po_rec/features/session/card_answer.dart';
import 'package:rec_po_rec/features/session/card_cover.dart';
import 'package:rec_po_rec/features/session/card_menu_button.dart';
import 'package:rec_po_rec/features/session/card_scroll_body.dart';
import 'package:rec_po_rec/features/session/choice_list.dart';
import 'package:rec_po_rec/features/session/form_hint_line.dart';
import 'package:rec_po_rec/features/session/form_sentence_text.dart';
import 'package:rec_po_rec/features/session/prompt_header.dart';
import 'package:rec_po_rec/features/session/session_controller.dart';
import 'package:rec_po_rec/features/session/typing_card_body.dart';

/// A closed form card (ADR 0004, decision 1): the sentence with a gap in
/// place of the form, its translation, the word as the hint and the ways
/// to answer chosen for cards.
class FormPromptCard extends StatelessWidget {
  const new({
    required this.controller,
    required this.input,
    required this.onHint,
    super.key,
  });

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
    if (controller.answer.isTyping) {
      return TypingCardBody(
        cover: CardCover(
          caption: face,
          menu: CardMenuButton(word: card.word),
        ),
        input: _input(),
      );
    }

    return CardScrollBody(
      children: [
        PromptHeader(card: card, controller: controller),
        Column(spacing: 12, children: [const _Task(), face]),
        _AnswerArea(controller: controller, answer: controller.answer),
      ],
    );
  }

  AnswerInput _input() => AnswerInput(
    controller: input,
    task: 'Вставьте форму',
    target: controller.target,
    wrongAttempts: controller.answer.wrongAttempts,
    onSubmit: controller.submitTyped,
    onHint: onHint,
    onMode: controller.chooseMode,
  );
}

/// «ВСТАВЬТЕ ФОРМУ»; while typing, the empty field says it.
class _Task extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      'ВСТАВЬТЕ ФОРМУ',
      textAlign: TextAlign.center,
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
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

/// The ways to answer and the one in use.
class _AnswerArea extends StatelessWidget {
  const new({required this.controller, required this.answer});

  final SessionController controller;

  final CardAnswer answer;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        AnswerModeBar(selected: answer.mode, onSelected: controller.chooseMode),
        if (answer.isChoosing)
          FormChoiceList(
            forms: answer.formOptions,
            script: AppStoreScope.read(context).settings.script,
            onChosen: controller.chooseForm,
          ),
      ],
    );
  }
}
