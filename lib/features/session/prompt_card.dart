import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_button.dart';
import 'package:rec_po_rec/core/widgets/grammar_line.dart';
import 'package:rec_po_rec/core/widgets/serbian_word_text.dart';
import 'package:rec_po_rec/core/widgets/word_image.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/session/answer_input.dart';
import 'package:rec_po_rec/features/session/auto_speak.dart';
import 'package:rec_po_rec/features/session/card_photo_size.dart';
import 'package:rec_po_rec/features/session/card_scroll_body.dart';
import 'package:rec_po_rec/features/session/card_task.dart';
import 'package:rec_po_rec/features/session/card_word_text.dart';
import 'package:rec_po_rec/features/session/choice_list.dart';
import 'package:rec_po_rec/features/session/image_timing_rules.dart';
import 'package:rec_po_rec/features/session/prompt_menu.dart';
import 'package:rec_po_rec/features/session/session_controller.dart';
import 'package:rec_po_rec/features/session/session_voice.dart';
import 'package:rec_po_rec/features/session/short_grammar.dart';
import 'package:rec_po_rec/features/session/typing_card.dart';

/// A closed card in learning and review: what to recall («Как
/// по-сербски?»), the side of its direction and the way to answer in use
/// (`docs/product/learning.md`, «Заучивание»).
class PromptCard extends StatelessWidget {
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
    if (card == null) return const SizedBox.shrink();

    // Around both layouts: opening the answer field does not speak again.
    return AutoSpeak(
      latin: card.word.serbian,
      enabled: card.direction == Direction.recognition,
      child: controller.answer.isTyping
          ? TypingCard(
              card: card,
              input: _input(card),
              menu: PromptMenu(word: card.word, controller: controller),
            )
          : _ClosedCard(controller: controller, card: card),
    );
  }

  AnswerInput _input(SessionCard card) => AnswerInput(
    controller: input,
    task: card.direction == Direction.recognition
        ? 'Напишите перевод'
        : 'Напишите по-сербски',
    target: controller.target,
    wrongAttempts: controller.answer.wrongAttempts,
    onSubmit: controller.submitTyped,
    onHint: onHint,
    onReveal: controller.reveal,
  );
}

/// The card to recall silently, or with the options under the word.
class _ClosedCard extends StatelessWidget {
  const new({required this.controller, required this.card});

  final SessionController controller;

  final SessionCard card;

  @override
  Widget build(BuildContext context) {
    final answer = controller.answer;

    return CardScrollBody(
      children: [
        PromptMenu(word: card.word, controller: controller),
        _PromptFace(card: card, photoHeight: CardPhotoSize.closed(answer)),
        if (answer.isChoosing)
          ChoiceList(
            options: answer.options,
            target: controller.target,
            script: AppStoreScope.read(context).settings.script,
            onChosen: controller.choose,
          )
        else
          const SizedBox.shrink(),
      ],
    );
  }
}

/// The photo, by «когда показывать картинку», what to recall and the side
/// shown.
class _PromptFace extends StatelessWidget {
  const new({required this.card, required this.photoHeight});

  final SessionCard card;

  /// Smaller once a way to answer is open.
  final double photoHeight;

  @override
  Widget build(BuildContext context) {
    final timing = AppStoreScope.read(context).settings.imageTiming;
    final serbian = card.direction == Direction.recognition;
    final image =
        card.word.imageAsset != null &&
        showsImageFirst(timing, serbianShown: serbian);

    return Column(
      spacing: 12,
      children: [
        if (image) WordImage(path: card.word.imageAsset, height: photoHeight),
        CardTask(serbian ? 'Как по-русски?' : 'Как по-сербски?'),
        if (serbian) _SerbianPrompt(card: card) else _Translation(card),
      ],
    );
  }
}

class _SerbianPrompt extends StatelessWidget {
  const new({required this.card});

  final SessionCard card;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.read(context);
    final settings = store.settings;
    final word = card.word;

    return Column(
      spacing: 8,
      children: [
        SerbianWordText(
          word.serbian,
          script: settings.script,
          stressIndex: word.stressIndex,
          showStress: settings.showStress,
        ),
        GrammarLine(
          word: word,
          aspectPair: store.catalog.aspectPair(word.id),
          script: settings.script,
        ),
        SpeechButton(
          text: word.serbian,
          onPressed: SessionVoice.of(context).action(word.serbian),
        ),
      ],
    );
  }
}

/// The translation for production; the grammar only when it tells the word
/// from another one with the same translation.
class _Translation extends StatelessWidget {
  const new(this.card);

  final SessionCard card;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final catalog = AppStoreScope.read(context).catalog;
    final grammar = tellingGrammar(card.word, catalog.words);

    return Column(
      spacing: 6,
      children: [
        CardWordText(card.word.translation),
        if (grammar != null)
          Text(
            grammar,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
