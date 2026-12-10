import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/form_cell.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// «Карточка формы» (ADR 0004): one form of a word, drilled as a gap in
/// sentences where it stands. Its progress is kept under [key].
@immutable
class FormCard {
  const new({required this.word, required this.form, required this.sentences})
    : assert(sentences.length > 0, 'A form card has a sentence');

  /// The form cards of [word] built from its [sentences], in table order:
  /// the order of the first cell of each form's first sentence. A sentence
  /// whose cells are not in the word's tables, or do not hold its form, is
  /// left out: the dictionary changed, and the card waits until it has a
  /// sentence again.
  static List<FormCard> allOf(Word word, Iterable<FormSentence> sentences) {
    final byForm = <String, List<FormSentence>>{};
    for (final sentence in sentences.where((one) => _fits(word, one))) {
      (byForm[sentence.form] ??= []).add(sentence);
    }
    final cards = [
      for (final MapEntry(:key, :value) in byForm.entries)
        FormCard(word: word, form: key, sentences: List.unmodifiable(value)),
    ];

    return cards..sort(_inTableOrder);
  }

  final Word word;

  /// The form in lower case, as in the word's form tables.
  final String form;

  /// Sentences where the form stands, at least one.
  final List<FormSentence> sentences;

  CardKey get key => CardKey.form(word.id, form);

  /// The sentence shown on the answer [number] of the card: every review
  /// takes the next one.
  FormSentence sentenceFor(int number) => sentences[number % sentences.length];

  static bool _fits(Word word, FormSentence sentence) =>
      sentence.cells.isNotEmpty &&
      sentence.cells.every(
        (cell) => spellingsIn(word, cell).contains(sentence.form),
      );

  /// The spellings a cell of [word] holds, in lower case: `jesam, sam`
  /// holds two. Empty for a cell outside the tables.
  static List<String> spellingsIn(Word word, FormCell cell) {
    final row = word.forms
        .elementAtOrNull(cell.table)
        ?.rows
        .elementAtOrNull(cell.row);
    final value = row?.values.elementAtOrNull(cell.column) ?? '';

    return [
      for (final spelling in value.split(','))
        if (spelling.trim().isNotEmpty) spelling.trim().toLowerCase(),
    ];
  }

  static int _inTableOrder(FormCard first, FormCard second) {
    final a = first.sentences.first.cells.first;
    final b = second.sentences.first.cells.first;
    final order = [(a.table, b.table), (a.row, b.row), (a.column, b.column)];
    for (final (left, right) in order) {
      if (left != right) return left.compareTo(right);
    }

    return first.form.compareTo(second.form);
  }

  @override
  bool operator ==(Object other) => other is FormCard && other.key == key;

  @override
  int get hashCode => key.hashCode;

  @override
  String toString() => 'FormCard(${word.id}, $form)';
}
