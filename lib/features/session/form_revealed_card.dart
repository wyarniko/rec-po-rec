import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_button.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/forms_block.dart';
import 'package:rec_po_rec/domain/learning/form_explanation.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/script/answer_attempt.dart';
import 'package:rec_po_rec/features/session/answer_banner.dart';
import 'package:rec_po_rec/features/session/card_answer.dart';
import 'package:rec_po_rec/features/session/card_menu_button.dart';
import 'package:rec_po_rec/features/session/card_scroll_body.dart';
import 'package:rec_po_rec/features/session/form_hint_line.dart';
import 'package:rec_po_rec/features/session/form_sentence_text.dart';
import 'package:rec_po_rec/features/session/script_text.dart';
import 'package:rec_po_rec/features/session/session_voice.dart';

/// An open form card (ADR 0004, decision 1): the answer given, the whole
/// sentence with the form highlighted, its translation and what the form
/// is — «sam — настоящее время, 1-е лицо, ед. ч. от biti» — with the other
/// spellings of its cell. The word's tables follow, folded.
class FormRevealedCard extends StatelessWidget {
  const new({required this.card, required this.answer, super.key});

  final SessionCard card;

  final CardAnswer answer;

  @override
  Widget build(BuildContext context) {
    final form = card.form;
    final sentence = card.formSentence;
    if (form == null || sentence == null) return const SizedBox.shrink();
    final script = AppStoreScope.read(context).settings.script;

    return CardScrollBody(
      alignment: MainAxisAlignment.start,
      spacing: 14,
      children: [
        _TopRow(word: card.word, sentence: sentence, script: script),
        if (answer.hasGiven)
          AnswerBanner(
            answer: answer,
            target: AnswerTarget.serbian,
            script: script,
          ),
        FormSentenceText(sentence: sentence, script: script),
        _Translation(sentence: sentence),
        _Explanation(
          explanation: FormExplanation.of(form, sentence),
          word: card.word,
          script: script,
        ),
        FormsBlock(tables: card.word.forms, script: script),
      ],
    );
  }
}

/// The word, speech of the sentence and the card menu.
class _TopRow extends StatelessWidget {
  const new({required this.word, required this.sentence, required this.script});

  final Word word;

  final FormSentence sentence;

  final ScriptMode script;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 4,
      children: [
        Expanded(
          child: FormHintLine(
            word: word,
            script: script,
            textAlign: TextAlign.start,
          ),
        ),
        SpeechButton(
          text: sentence.serbian,
          onPressed: SessionVoice.of(context).action(sentence.serbian),
        ),
        CardMenuButton(word: word),
      ],
    );
  }
}

/// The Russian translation of the sentence.
class _Translation extends StatelessWidget {
  const new({required this.sentence});

  final FormSentence sentence;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      sentence.russian,
      textAlign: TextAlign.center,
      style: theme.textTheme.bodyLarge?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// «sam — настоящее время, 1-е лицо, ед. ч. от biti» and «Также: jesam».
class _Explanation extends StatelessWidget {
  const new({
    required this.explanation,
    required this.word,
    required this.script,
  });

  final FormExplanation explanation;

  final Word word;

  final ScriptMode script;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final variants = [
      for (final variant in explanation.variants) inScript(variant, script),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            _CellLine(explanation: explanation, word: word, script: script),
            if (variants.isNotEmpty)
              Text(
                'Также: ${variants.join(', ')}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// «sam — настоящее время, 1-е лицо, ед. ч. от biti».
class _CellLine extends StatelessWidget {
  const new({
    required this.explanation,
    required this.word,
    required this.script,
  });

  final FormExplanation explanation;

  final Word word;

  final ScriptMode script;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final serbian = TextStyle(
      fontFamily: AppTheme.serbianFontFamily,
      fontWeight: FontWeight.w700,
      color: theme.colorScheme.onSurface,
    );

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: inScript(explanation.form, script), style: serbian),
          TextSpan(text: ' — ${explanation.cellsText} от '),
          TextSpan(text: inScript(word.serbian, script), style: serbian),
        ],
      ),
      style: theme.textTheme.bodyLarge?.copyWith(
        color: theme.colorScheme.onSurface,
      ),
    );
  }
}
