import 'dart:convert';

import 'package:rec_po_rec/data/dictionary/dictionary_json.dart';
import 'package:rec_po_rec/data/sqlite/sql_values.dart';
import 'package:rec_po_rec/domain/model/grammar.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// Maps a [Word] to a row of the `words` table (dictionary database) or the
/// `custom_words` table (user database), which share their columns. Forms
/// and examples are JSON in the dictionary file format; category ids live in
/// a separate membership table.
abstract final class WordRows {
  static Map<String, Object?> toRow(Word word) => {
    'id': word.id,
    'serbian': word.serbian,
    'translation': word.translation,
    'frequency_rank': word.frequencyRank,
    'part_of_speech': word.partOfSpeech?.name,
    'gender': word.gender?.name,
    'aspect': word.aspect?.name,
    'aspect_pair_id': word.aspectPairId,
    'first_person': word.firstPerson,
    'stress_index': word.stressIndex,
    'forms': jsonEncode(DictionaryJson.formsToJson(word.forms)),
    'examples': jsonEncode(DictionaryJson.examplesToJson(word.examples)),
    'image': word.imageAsset,
    'is_false_friend': SqlValues.flag(value: word.isFalseFriend),
    'is_translation_unverified': SqlValues.flag(
      value: word.isTranslationUnverified,
    ),
  };

  static Word fromRow(
    Map<String, Object?> row, {
    required List<String> categoryIds,
    bool isCustom = false,
  }) => Word(
    id: row['id']! as String,
    serbian: row['serbian']! as String,
    translation: row['translation']! as String,
    frequencyRank: row['frequency_rank']! as int,
    partOfSpeech: SqlValues.readEnum(
      PartOfSpeech.values,
      row['part_of_speech'],
    ),
    gender: SqlValues.readEnum(Gender.values, row['gender']),
    aspect: SqlValues.readEnum(Aspect.values, row['aspect']),
    aspectPairId: row['aspect_pair_id'] as String?,
    firstPerson: row['first_person'] as String?,
    stressIndex: row['stress_index'] as int?,
    forms: DictionaryJson.formsFromJson(_json(row, 'forms')),
    examples: DictionaryJson.examplesFromJson(_json(row, 'examples')),
    imageAsset: row['image'] as String?,
    isFalseFriend: _flag(row, 'is_false_friend'),
    isTranslationUnverified: _flag(row, 'is_translation_unverified'),
    categoryIds: categoryIds,
    isCustom: isCustom,
  );

  static Object? _json(Map<String, Object?> row, String column) =>
      jsonDecode(row[column]! as String);

  static bool _flag(Map<String, Object?> row, String column) =>
      SqlValues.readFlag(row[column]);

  /// Groups membership rows (`word_id`, `category_id`, ordered by position)
  /// into word id → category ids.
  static Map<String, List<String>> groupMemberships(
    List<Map<String, Object?>> rows,
  ) {
    final result = <String, List<String>>{};
    for (final row in rows) {
      final wordId = row['word_id']! as String;
      (result[wordId] ??= []).add(row['category_id']! as String);
    }

    return result;
  }
}
