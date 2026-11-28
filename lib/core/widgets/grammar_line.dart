import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/grammar.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

/// Grammar line of a word: «сущ. · ж. р.» for a noun,
/// «глагол · несов. вид · пара: napisati · 1 л.: …» for a verb. The aspect
/// pair is a link. A phrase has no grammar line: nothing is drawn.
///
/// Serbian parts follow [script]: Cyrillic for [ScriptMode.cyrillicOnly],
/// Latin otherwise.
class GrammarLine extends StatelessWidget {
  const new({
    required this.word,
    this.aspectPair,
    this.onAspectPairTap,
    this.script = ScriptMode.both,
    super.key,
  });

  /// Russian abbreviations of the parts of speech.
  static const Map<PartOfSpeech, String> partOfSpeechLabels = {
    PartOfSpeech.noun: 'сущ.',
    PartOfSpeech.verb: 'глагол',
    PartOfSpeech.adjective: 'прил.',
    PartOfSpeech.pronoun: 'мест.',
    PartOfSpeech.numeral: 'числ.',
    PartOfSpeech.adverb: 'нареч.',
    PartOfSpeech.preposition: 'предлог',
    PartOfSpeech.conjunction: 'союз',
    PartOfSpeech.particle: 'частица',
    PartOfSpeech.interjection: 'междом.',
  };

  static const Map<Gender, String> genderLabels = {
    Gender.masculine: 'м. р.',
    Gender.feminine: 'ж. р.',
    Gender.neuter: 'ср. р.',
  };

  static const Map<Aspect, String> aspectLabels = {
    Aspect.imperfective: 'несов. вид',
    Aspect.perfective: 'сов. вид',
  };

  final Word word;

  /// The other verb of the aspect pair, found by [Word.aspectPairId].
  final Word? aspectPair;

  /// Opens the pair verb; receives its id. `null` shows the pair as text.
  final ValueChanged<String>? onAspectPairTap;

  final ScriptMode script;

  @override
  Widget build(BuildContext context) {
    final partOfSpeech = word.partOfSpeech;
    if (partOfSpeech == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final pair = aspectPair;
    final firstPerson = word.firstPerson;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(_head(partOfSpeech), style: style),
        if (pair != null) ...[
          Text(' · пара: ', style: style),
          _PairLink(text: _serbian(pair.serbian), onTap: _pairTap(pair.id)),
        ],
        if (firstPerson != null)
          Text(' · 1 л.: ${_serbian(firstPerson)}', style: style),
      ],
    );
  }

  String _head(PartOfSpeech partOfSpeech) => [
    partOfSpeechLabels[partOfSpeech],
    genderLabels[word.gender],
    aspectLabels[word.aspect],
  ].nonNulls.join(' · ');

  String _serbian(String latin) => script == ScriptMode.cyrillicOnly
      ? Transliterator.toCyrillic(latin)
      : latin;

  VoidCallback? _pairTap(String id) {
    final onTap = onAspectPairTap;

    return onTap == null ? null : () => onTap(id);
  }
}

/// The aspect pair verb: underlined, with a touch target of at least 44.
class _PairLink extends StatelessWidget {
  const new({required this.text, required this.onTap});

  final String text;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = onTap == null
        ? theme.colorScheme.onSurfaceVariant
        : theme.colorScheme.primary;

    return Semantics(
      link: onTap != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Center(
            widthFactor: 1,
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
                decoration: onTap == null ? null : TextDecoration.underline,
                decorationColor: color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
