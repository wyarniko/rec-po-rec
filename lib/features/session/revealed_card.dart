import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/examples_list.dart';
import 'package:rec_po_rec/core/widgets/forms_block.dart';
import 'package:rec_po_rec/core/widgets/grammar_line.dart';
import 'package:rec_po_rec/core/widgets/serbian_word_text.dart';
import 'package:rec_po_rec/core/widgets/speak_button.dart';
import 'package:rec_po_rec/core/widgets/word_badges.dart';
import 'package:rec_po_rec/core/widgets/word_image.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/script/answer_attempt.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/session/answer_banner.dart';
import 'package:rec_po_rec/features/session/auto_speak.dart';
import 'package:rec_po_rec/features/session/card_answer.dart';
import 'package:rec_po_rec/features/session/card_menu_button.dart';
import 'package:rec_po_rec/features/session/card_photo_size.dart';
import 'package:rec_po_rec/features/session/card_scroll_body.dart';
import 'package:rec_po_rec/features/session/image_timing_rules.dart';
import 'package:rec_po_rec/features/session/session_voice.dart';

/// An open card in learning and review: the word in both views, grammar,
/// marks, photo, examples and the folded «Формы». A wrong answer is shown
/// and «не знаю» suggested, but the swipe decides.
class RevealedCard extends StatelessWidget {
  const new({required this.card, required this.answer, super.key});

  final SessionCard card;

  final CardAnswer answer;

  /// Space above each part of the card.
  static const gap = EdgeInsets.only(top: 14);

  @override
  Widget build(BuildContext context) {
    final settings = AppStoreScope.read(context).settings;

    return CardScrollBody(
      alignment: MainAxisAlignment.start,
      spacing: 0,
      children: [
        _TopRow(word: card.word),
        if (answer.hasGiven)
          Padding(
            padding: gap,
            child: AnswerBanner(
              answer: answer,
              target: card.direction == Direction.recognition
                  ? AnswerTarget.translation
                  : AnswerTarget.serbian,
              script: settings.script,
            ),
          ),
        _WordBlock(card: card, wrong: answer.isWrong),
        _Marks(word: card.word),
        _Details(word: card.word),
      ],
    );
  }
}

/// The Serbian word in the chosen script with its grammar line, and the
/// hint after a wrong answer.
class _WordBlock extends StatelessWidget {
  const new({required this.card, required this.wrong});

  final SessionCard card;

  final bool wrong;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.read(context);
    final settings = store.settings;
    final word = card.word;

    return Column(
      children: [
        Padding(
          padding: RevealedCard.gap,
          child: AutoSpeak(
            latin: word.serbian,
            enabled: card.direction == Direction.production,
            child: _Serbian(word: word),
          ),
        ),
        GrammarLine(
          word: word,
          aspectPair: store.catalog.aspectPair(word.id),
          onAspectPairTap: (id) => openWordDetails(context, id),
          script: settings.script,
        ),
        if (wrong)
          Padding(
            padding: RevealedCard.gap,
            child: _SuggestDontKnow(phase: card.phase),
          ),
      ],
    );
  }
}

class _Serbian extends StatelessWidget {
  const new({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    final settings = AppStoreScope.read(context).settings;

    return SerbianWordText(
      word.serbian,
      script: settings.script,
      stressIndex: word.stressIndex,
      showStress: settings.showStress,
    );
  }
}

/// Marks of the word and its photo, by «когда показывать картинку».
class _Marks extends StatelessWidget {
  const new({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    final timing = AppStoreScope.read(context).settings.imageTiming;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (word.isFalseFriend || word.isTranslationUnverified)
          Padding(
            padding: RevealedCard.gap,
            child: WordBadges(
              falseFriend: word.isFalseFriend,
              translationUnverified: word.isTranslationUnverified,
            ),
          ),
        if (word.imageAsset != null && showsImageOpen(timing))
          Padding(
            padding: RevealedCard.gap,
            child: WordImage(path: word.imageAsset, height: CardPhotoSize.open),
          ),
      ],
    );
  }
}

/// Examples and the folded «Формы»: built only on the open card.
class _Details extends StatelessWidget {
  const new({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    final script = AppStoreScope.read(context).settings.script;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (word.examples.isNotEmpty)
          Padding(
            padding: RevealedCard.gap,
            child: ExamplesList(
              examples: word.examples,
              word: word.serbian,
              script: script,
              onSpeak: SessionVoice.of(context).exampleAction,
            ),
          ),
        if (word.forms.isNotEmpty)
          Padding(
            padding: RevealedCard.gap,
            child: FormsBlock(tables: word.forms, script: script),
          ),
      ],
    );
  }
}

/// «Перевод: …», speech and the card menu.
class _TopRow extends StatelessWidget {
  const new({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Row(
      spacing: 4,
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              text: 'Перевод: ',
              children: [
                TextSpan(
                  text: word.translation,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            style: style,
          ),
        ),
        SpeakButton(onPressed: SessionVoice.of(context).action(word.serbian)),
        CardMenuButton(word: word),
      ],
    );
  }
}

/// «Похоже, стоит показать ещё» after a wrong answer.
class _SuggestDontKnow extends StatelessWidget {
  const new({required this.phase});

  final LearningPhase phase;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.dontKnowContainer,
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Text(
          phase == LearningPhase.review
              ? 'Похоже, стоит повторить ещё раз'
              : 'Похоже, стоит показать ещё',
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: palette.dontKnow),
        ),
      ),
    );
  }
}
