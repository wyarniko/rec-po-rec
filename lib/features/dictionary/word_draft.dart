import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/app/photo_storage.dart';
import 'package:rec_po_rec/domain/model/example.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/script/text_normalizer.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

/// What the person typed and chose in the word editor, before it becomes
/// an own word or an edit of a built-in word. Serbian text may be in either
/// script; it is kept in Latin script.
@immutable
class WordDraft {
  const new({
    required this.serbian,
    required this.translation,
    this.examples = const [],
    this.imagePath,
  });

  /// Sort position of own words: after every built-in word.
  static const int customRank = 1 << 30;

  /// The Serbian text as typed.
  final String serbian;

  final String translation;

  /// Example sentences and their translations as typed; pairs left empty
  /// are dropped.
  final List<Example> examples;

  /// The photo: the person's own photo, the shipped asset of a built-in
  /// word or `null`.
  final String? imagePath;

  /// The Serbian text in Latin script, without extra spaces.
  String get latin => toLatin(serbian);

  /// The translation without extra spaces.
  String get cleanTranslation => TextNormalizer.squeeze(translation);

  /// Filled examples, their sentences in Latin script.
  List<Example> get cleanExamples => [
    for (final example in examples)
      if (!_isEmpty(example))
        Example(
          serbian: toLatin(example.serbian),
          russian: TextNormalizer.squeeze(example.russian),
        ),
  ];

  /// Serbian text in either script as Latin without extra spaces.
  static String toLatin(String text) => Transliterator.toLatin(
    TextNormalizer.squeeze(TextNormalizer.composeDiacritics(text)),
  );

  /// Why [text] cannot be the Serbian word; `null` when it can.
  static String? serbianError(String? text) {
    final latin = toLatin(text ?? '');
    if (latin.isEmpty) return 'Введите сербское слово';

    return Transliterator.isCyrillic(latin)
        ? 'Только буквы сербского алфавита'
        : null;
  }

  static String? translationError(String? text) =>
      TextNormalizer.squeeze(text ?? '').isEmpty ? 'Введите перевод' : null;

  /// Why the sentence of an example is not right; `other` is its
  /// translation. An example is optional, but needs both halves.
  static String? exampleError(String? sentence, String other) {
    final latin = toLatin(sentence ?? '');
    if (latin.isEmpty) {
      return other.trim().isEmpty
          ? null
          : 'Добавьте пример или уберите перевод';
    }

    return Transliterator.isCyrillic(latin)
        ? 'Только буквы сербского алфавита'
        : null;
  }

  /// Why the translation of an example is not right; `sentence` is the
  /// example itself.
  static String? exampleTranslationError(String? text, String sentence) =>
      sentence.trim().isNotEmpty && (text ?? '').trim().isEmpty
      ? 'Добавьте перевод примера'
      : null;

  /// The own word [id] in [categoryIds] with [imagePath]; [previous] is the
  /// word being edited.
  Word toCustomWord({
    required String id,
    required List<String> categoryIds,
    Word? previous,
  }) => Word(
    id: id,
    serbian: latin,
    translation: cleanTranslation,
    frequencyRank: previous?.frequencyRank ?? customRank,
    examples: cleanExamples,
    imageAsset: imagePath,
    categoryIds: categoryIds,
    isCustom: true,
  );

  /// The edit of the built-in word [wordId]: its translation, examples and
  /// the person's own photo. A shipped photo is not stored, so a newer
  /// dictionary can change it.
  WordEdit toEdit(String wordId) => WordEdit(
    wordId: wordId,
    translation: cleanTranslation,
    examples: cleanExamples,
    imagePath: PhotoStorage.isOwn(imagePath) ? imagePath : null,
  );

  /// Whether the draft changes nothing in [word].
  bool sameAs(Word word) =>
      latin == word.serbian &&
      cleanTranslation == word.translation &&
      listEquals(cleanExamples, word.examples) &&
      imagePath == word.imageAsset;

  static bool _isEmpty(Example example) =>
      example.serbian.trim().isEmpty && example.russian.trim().isEmpty;
}
