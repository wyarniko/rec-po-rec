import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_button.dart';
import 'package:rec_po_rec/core/widgets/answer_mode_bar.dart';
import 'package:rec_po_rec/core/widgets/grammar_line.dart';
import 'package:rec_po_rec/core/widgets/serbian_word_text.dart';
import 'package:rec_po_rec/core/widgets/word_image.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/session/answer_input.dart';
import 'package:rec_po_rec/features/session/auto_speak.dart';
import 'package:rec_po_rec/features/session/card_answer.dart';
import 'package:rec_po_rec/features/session/card_label.dart';
import 'package:rec_po_rec/features/session/card_menu_button.dart';
import 'package:rec_po_rec/features/session/card_photo_size.dart';
import 'package:rec_po_rec/features/session/card_scroll_body.dart';
import 'package:rec_po_rec/features/session/card_word_text.dart';
import 'package:rec_po_rec/features/session/choice_list.dart';
import 'package:rec_po_rec/features/session/image_timing_rules.dart';
import 'package:rec_po_rec/features/session/review_label.dart';
import 'package:rec_po_rec/features/session/session_controller.dart';
import 'package:rec_po_rec/features/session/session_voice.dart';
import 'package:rec_po_rec/features/session/short_grammar.dart';

/// A closed card in learning and review: what to recall («ВСПОМНИТЕ
/// ПО-СЕРБСКИ»), the side of its direction and the ways to answer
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
    final answer = controller.answer;

    return CardScrollBody(
      children: [
        _PromptHeader(card: card, controller: controller),
        _PromptFace(card: card, photoHeight: CardPhotoSize.closed(answer)),
        _AnswerArea(owner: this, answer: answer),
      ],
    );
  }
}

/// «2-й раз · прошло 3 ч» on review and the card menu.
class _PromptHeader extends StatelessWidget {
  const new({required this.card, required this.controller});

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
        _Task(serbian ? 'ВСПОМНИТЕ ПЕРЕВОД' : 'ВСПОМНИТЕ ПО-СЕРБСКИ'),
        if (serbian) _SerbianPrompt(card: card) else _Translation(card),
      ],
    );
  }
}

/// What to recall, above the word.
class _Task extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      text,
      textAlign: TextAlign.center,
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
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

    return AutoSpeak(
      latin: word.serbian,
      child: Column(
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
      ),
    );
  }
}

/// The translation for production: the Serbian word is the answer, so the
/// grammar goes without Serbian text.
class _Translation extends StatelessWidget {
  const new(this.card);

  final SessionCard card;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final grammar = shortGrammar(card.word);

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

/// The ways to answer and the one in use.
class _AnswerArea extends StatelessWidget {
  const new({required this.owner, required this.answer});

  final PromptCard owner;

  final CardAnswer answer;

  @override
  Widget build(BuildContext context) {
    final controller = owner.controller;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        AnswerModeBar(selected: answer.mode, onSelected: controller.chooseMode),
        if (answer.isTyping)
          AnswerInput(
            controller: owner.input,
            target: controller.target,
            wrongAttempts: answer.wrongAttempts,
            onSubmit: controller.submitTyped,
            onHint: owner.onHint,
          ),
        if (answer.isChoosing)
          ChoiceList(
            options: answer.options,
            target: controller.target,
            script: AppStoreScope.read(context).settings.script,
            onChosen: controller.choose,
          ),
      ],
    );
  }
}
