import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/widgets/answer_mode_bar.dart';
import 'package:rec_po_rec/core/widgets/grammar_line.dart';
import 'package:rec_po_rec/core/widgets/serbian_word_text.dart';
import 'package:rec_po_rec/core/widgets/speak_button.dart';
import 'package:rec_po_rec/core/widgets/word_image.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/session/answer_input.dart';
import 'package:rec_po_rec/features/session/auto_speak.dart';
import 'package:rec_po_rec/features/session/card_answer.dart';
import 'package:rec_po_rec/features/session/card_label.dart';
import 'package:rec_po_rec/features/session/card_photo_size.dart';
import 'package:rec_po_rec/features/session/card_scroll_body.dart';
import 'package:rec_po_rec/features/session/card_word_text.dart';
import 'package:rec_po_rec/features/session/choice_list.dart';
import 'package:rec_po_rec/features/session/image_timing_rules.dart';
import 'package:rec_po_rec/features/session/session_controller.dart';
import 'package:rec_po_rec/features/session/session_voice.dart';
import 'package:rec_po_rec/features/session/short_grammar.dart';

/// A closed card in learning and review: the side of its direction and the
/// three ways to answer (`docs/product/learning.md`, «Заучивание»).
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
        _PromptHeader(card: card),
        _PromptFace(card: card, photoHeight: CardPhotoSize.closed(answer)),
        _AnswerArea(owner: this, answer: answer),
      ],
    );
  }
}

/// The photo, by «когда показывать картинку», and the side shown.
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
        if (serbian) _SerbianPrompt(card: card) else _Translation(card),
      ],
    );
  }
}

/// «Повторение N» and the direction of the card.
class _PromptHeader extends StatelessWidget {
  const new({required this.card});

  final SessionCard card;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final review = card.phase == LearningPhase.review;

    return Row(
      spacing: 8,
      children: [
        if (review)
          CardLabel(
            'Повторение ${card.reviewNumber}',
            filled: true,
            icon: Icons.replay,
          ),
        Expanded(
          child: Text(
            card.direction == Direction.recognition
                ? 'сербский → русский'
                : 'русский → сербский',
            textAlign: review ? TextAlign.end : TextAlign.start,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _SerbianPrompt extends StatelessWidget {
  const new({required this.card});

  final SessionCard card;

  @override
  Widget build(BuildContext context) {
    final settings = AppStoreScope.read(context).settings;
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
            aspectPair: AppStoreScope.read(context).catalog.aspectPair(word.id),
            script: settings.script,
          ),
          if (card.phase == LearningPhase.review)
            const _Caption('вспомните перевод'),
          SpeakButton(onPressed: SessionVoice.of(context).action(word.serbian)),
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
    final caption = [
      ?shortGrammar(card.word),
      if (card.phase == LearningPhase.review) 'вспомните слово по-сербски',
    ].join(' · ');

    return Column(
      spacing: 8,
      children: [
        CardWordText(card.word.translation),
        if (caption.isNotEmpty) _Caption(caption),
      ],
    );
  }
}

class _Caption extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      text,
      textAlign: TextAlign.center,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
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
