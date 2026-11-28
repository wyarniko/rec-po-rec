import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/model/example.dart';
import 'package:rec_po_rec/domain/model/form_table.dart';
import 'package:rec_po_rec/domain/model/grammar.dart';

/// A dictionary unit: a Serbian word or phrase with its Russian translation.
///
/// Serbian text is stored in Latin script; Cyrillic is derived by
/// transliteration and never stored. See `docs/product/dictionary.md`.
@immutable
class Word {
  const new({
    required this.id,
    required this.serbian,
    required this.translation,
    required this.frequencyRank,
    this.partOfSpeech,
    this.gender,
    this.aspect,
    this.aspectPairId,
    this.firstPerson,
    this.stressIndex,
    this.forms = const [],
    this.examples = const [],
    this.imageAsset,
    this.isFalseFriend = false,
    this.isTranslationUnverified = false,
    this.categoryIds = const [],
    this.isCustom = false,
    this.isEdited = false,
  });

  /// Permanent identifier; progress and user edits are bound to it.
  final String id;

  /// Dictionary form in Latin script.
  final String serbian;

  /// Short Russian translation; several meanings are separated by commas.
  final String translation;

  /// Lower is more frequent; orders new words on selection.
  final int frequencyRank;

  /// `null` for a phrase.
  final PartOfSpeech? partOfSpeech;

  /// Gender of a noun.
  final Gender? gender;

  /// Aspect of a verb.
  final Aspect? aspect;

  /// Id of the other verb of the aspect pair.
  final String? aspectPairId;

  /// First person singular present tense of a verb, in Latin script.
  final String? firstPerson;

  /// Index in [serbian] of the stressed vowel, when the sources have it.
  final int? stressIndex;

  /// Inflection tables shown in the "Формы" block.
  final List<FormTable> forms;

  /// Up to three examples.
  final List<Example> examples;

  /// Asset path of the photo, or a file path for a user's own photo.
  final String? imageAsset;

  /// Marked "ложный друг" on the card.
  final bool isFalseFriend;

  /// Marked "перевод не проверен" on the card.
  final bool isTranslationUnverified;

  /// Categories the word belongs to.
  final List<String> categoryIds;

  /// Added by the user rather than shipped with the dictionary.
  final bool isCustom;

  /// A built-in word whose translation, examples or photo the user changed.
  final bool isEdited;

  /// A phrase has no part of speech, grammar line or forms.
  bool get isPhrase => partOfSpeech == null;

  Word copyWith({
    String? translation,
    List<Example>? examples,
    String? imageAsset,
    List<String>? categoryIds,
    bool? isEdited,
  }) {
    return Word(
      id: id,
      serbian: serbian,
      translation: translation ?? this.translation,
      frequencyRank: frequencyRank,
      partOfSpeech: partOfSpeech,
      gender: gender,
      aspect: aspect,
      aspectPairId: aspectPairId,
      firstPerson: firstPerson,
      stressIndex: stressIndex,
      forms: forms,
      examples: examples ?? this.examples,
      imageAsset: imageAsset ?? this.imageAsset,
      isFalseFriend: isFalseFriend,
      isTranslationUnverified: isTranslationUnverified,
      categoryIds: categoryIds ?? this.categoryIds,
      isCustom: isCustom,
      isEdited: isEdited ?? this.isEdited,
    );
  }

  @override
  bool operator ==(Object other) => other is Word && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Word($id, $serbian — $translation)';
}
