import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_button.dart';
import 'package:rec_po_rec/core/widgets/grammar_line.dart';
import 'package:rec_po_rec/core/widgets/serbian_word_text.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/session/answer_input.dart';
import 'package:rec_po_rec/features/session/card_cover.dart';
import 'package:rec_po_rec/features/session/card_word_text.dart';
import 'package:rec_po_rec/features/session/image_timing_rules.dart';
import 'package:rec_po_rec/features/session/session_voice.dart';
import 'package:rec_po_rec/features/session/short_grammar.dart';
import 'package:rec_po_rec/features/session/typing_card_body.dart';

/// A closed word card with «Писать ответ» chosen: the photo as its cover, by
/// «когда показывать картинку», the side shown over it, [menu] in the corner
/// and [input].
class TypingCard extends StatelessWidget {
  const new({
    required this.card,
    required this.menu,
    required this.input,
    super.key,
  });

  final SessionCard card;

  final Widget menu;

  final AnswerInput input;

  @override
  Widget build(BuildContext context) {
    final word = card.word;
    final serbian = card.direction == Direction.recognition;
    final timing = AppStoreScope.read(context).settings.imageTiming;
    final photo = showsImageFirst(timing, serbianShown: serbian)
        ? word.imageAsset
        : null;
    final speak = serbian
        ? SessionVoice.of(context).action(word.serbian)
        : null;

    return TypingCardBody(
      cover: CardCover(
        photo: photo,
        caption: serbian
            ? _SerbianCaption(card: card, onPhoto: photo != null)
            : _Translation(card: card, onPhoto: photo != null),
        menu: menu,
        speech: speak == null
            ? null
            : SpeechButton(text: word.serbian, onPressed: speak),
      ),
      input: input,
    );
  }
}

/// The translation; the grammar only when it tells the word from another one
/// with the same translation.
class _Translation extends StatelessWidget {
  const new({required this.card, required this.onPhoto});

  final SessionCard card;

  final bool onPhoto;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final catalog = AppStoreScope.read(context).catalog;
    final grammar = tellingGrammar(card.word, catalog.words);
    final align = onPhoto ? TextAlign.start : TextAlign.center;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        CardWordText(
          card.word.translation,
          fontSize: onPhoto ? 32 : 40,
          textAlign: align,
        ),
        if (grammar != null)
          Text(
            grammar,
            textAlign: align,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// The Serbian word with its grammar, when the translation is the answer.
class _SerbianCaption extends StatelessWidget {
  const new({required this.card, required this.onPhoto});

  final SessionCard card;

  final bool onPhoto;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.read(context);
    final settings = store.settings;
    final word = card.word;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: onPhoto
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      spacing: 4,
      children: [
        SerbianWordText(
          word.serbian,
          script: settings.script,
          stressIndex: word.stressIndex,
          showStress: settings.showStress,
          size: onPhoto ? SerbianTextSize.title : SerbianTextSize.display,
          textAlign: onPhoto ? TextAlign.start : TextAlign.center,
        ),
        GrammarLine(
          word: word,
          aspectPair: store.catalog.aspectPair(word.id),
          script: settings.script,
        ),
      ],
    );
  }
}
