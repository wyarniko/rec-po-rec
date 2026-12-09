import 'dart:convert';

import 'package:rec_po_rec/data/dictionary/dictionary_data.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/example.dart';
import 'package:rec_po_rec/domain/model/form_cell.dart';
import 'package:rec_po_rec/domain/model/form_sentence.dart';
import 'package:rec_po_rec/domain/model/form_table.dart';
import 'package:rec_po_rec/domain/model/grammar.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// Converts the dictionary file format to models and back.
///
/// ```json
/// {
///   "version": 1,
///   "categories": [{"id": "first-words", "title": "Первые слова",
///                   "sortOrder": 10, "group": null}],
///   "words": [{
///     "id": "voda", "serbian": "voda", "translation": "вода", "rank": 1,
///     "pos": "noun", "gender": "feminine", "aspect": null, "pair": null,
///     "firstPerson": null, "stress": 1,
///     "forms": [{"title": "…", "columns": ["…"],
///                "rows": [{"label": "…", "values": ["…"]}]}],
///     "examples": [{"serbian": "…", "russian": "…"}],
///     "formSentences": [{"form": "…", "cells": [[0, 1, 0]],
///                        "serbian": "…", "russian": "…"}], "image": null,
///     "falseFriend": false, "unverified": false,
///     "categories": ["first-words"], "sources": {"translation": "…"}
///   }]
/// }
/// ```
///
/// Required: `version`; `id`, `title`, `sortOrder` of a category; `id`,
/// `serbian`, `translation`, `rank` of a word. Everything else may be
/// absent or `null`. Enums are written by their Dart names (`noun`,
/// `feminine`, `imperfective`); `stress` is the index of the stressed vowel
/// in `serbian`; `pair` is the id of the other verb of the aspect pair;
/// a cell of a form sentence is `[table, row, column]`, indices into `forms`.
/// Decoding is strict: a missing required field, a value of the wrong type
/// or an unknown enum name throws a [FormatException] that names the word
/// or category.
abstract final class DictionaryJson {
  static final _versionPattern = RegExp(r'"version"\s*:\s*(\d+)');

  static DictionaryData decode(String source) {
    final root = _JsonObject.from(jsonDecode(source), 'dictionary');
    final words = root.objects('words');

    return DictionaryData(
      version: root.integer('version'),
      categories: [
        for (final category in root.objects('categories')) _category(category),
      ],
      words: [for (final word in words) _word(word)],
      sources: {
        for (final word in words) word.string('id'): word.stringMap('sources'),
      },
      formSentences: {
        for (final word in words)
          if (formSentencesFromJson(word.value<List<Object?>?>('formSentences'))
              case final sentences when sentences.isNotEmpty)
            word.string('id'): sentences,
      },
    );
  }

  /// Writes [data] with two-space indentation, `version` first.
  static String encode(DictionaryData data) {
    final json = {
      'version': data.version,
      'categories': [
        for (final category in data.categories) categoryToJson(category),
      ],
      'words': [
        for (final word in data.words)
          wordToJson(
            word,
            sources: data.sources[word.id] ?? const {},
            formSentences: data.formSentences[word.id] ?? const [],
          ),
      ],
    };

    return const JsonEncoder.withIndent('  ').convert(json);
  }

  /// Reads `version` without decoding the whole file; `null` if it is not
  /// found.
  static int? peekVersion(String source) {
    final match = _versionPattern.firstMatch(source);

    return match == null ? null : int.parse(match.group(1)!);
  }

  static Category categoryFromJson(Map<String, Object?> json) =>
      _category(_JsonObject(json, 'category'));

  static Map<String, Object?> categoryToJson(Category category) => {
    'id': category.id,
    'title': category.title,
    'sortOrder': category.sortOrder,
    'group': category.groupTitle,
  };

  static Word wordFromJson(Map<String, Object?> json) =>
      _word(_JsonObject(json, 'word'));

  static Map<String, Object?> wordToJson(
    Word word, {
    Map<String, String> sources = const {},
    List<FormSentence> formSentences = const [],
  }) => {
    'id': word.id,
    'serbian': word.serbian,
    'translation': word.translation,
    'rank': word.frequencyRank,
    'pos': word.partOfSpeech?.name,
    'gender': word.gender?.name,
    'aspect': word.aspect?.name,
    'pair': word.aspectPairId,
    'firstPerson': word.firstPerson,
    'stress': word.stressIndex,
    'forms': formsToJson(word.forms),
    'examples': examplesToJson(word.examples),
    'formSentences': formSentencesToJson(formSentences),
    'image': word.imageAsset,
    'falseFriend': word.isFalseFriend,
    'unverified': word.isTranslationUnverified,
    'categories': word.categoryIds,
    'sources': sources,
  };

  /// Decodes a JSON list of form tables, as stored in the `forms` field.
  static List<FormTable> formsFromJson(Object? json) => [
    for (final table in _JsonObject.list(json, 'forms')) _formTable(table),
  ];

  static List<Object?> formsToJson(List<FormTable> forms) => [
    for (final table in forms)
      {
        'title': table.title,
        'columns': table.columns,
        'rows': [
          for (final row in table.rows)
            {'label': row.label, 'values': row.values},
        ],
      },
  ];

  /// Decodes a JSON list of examples, as stored in the `examples` field.
  static List<Example> examplesFromJson(Object? json) => [
    for (final example in _JsonObject.list(json, 'examples'))
      Example(
        serbian: example.string('serbian'),
        russian: example.string('russian'),
      ),
  ];

  static List<Object?> examplesToJson(List<Example> examples) => [
    for (final example in examples)
      {'serbian': example.serbian, 'russian': example.russian},
  ];

  /// Decodes a JSON list of form sentences, as stored in the
  /// `formSentences` field.
  static List<FormSentence> formSentencesFromJson(Object? json) => [
    for (final sentence in _JsonObject.list(json, 'formSentences'))
      FormSentence(
        form: sentence.string('form'),
        cells: [
          for (final cell in sentence.value<List<Object?>>('cells'))
            _formCell(cell),
        ],
        serbian: sentence.string('serbian'),
        russian: sentence.string('russian'),
      ),
  ];

  static List<Object?> formSentencesToJson(List<FormSentence> sentences) => [
    for (final sentence in sentences)
      {
        'form': sentence.form,
        'cells': [
          for (final cell in sentence.cells)
            [cell.table, cell.row, cell.column],
        ],
        'serbian': sentence.serbian,
        'russian': sentence.russian,
      },
  ];

  static FormCell _formCell(Object? json) => switch (json) {
    [final int table, final int row, final int column] => FormCell(
      table: table,
      row: row,
      column: column,
    ),
    _ => throw FormatException(
      'formSentences: a cell must be [table, row, column], got $json',
    ),
  };

  static Category _category(_JsonObject json) {
    final context = json.named('category ${json.string('id')}');

    return Category(
      id: context.string('id'),
      title: context.string('title'),
      sortOrder: context.integer('sortOrder'),
      groupTitle: context.optionalString('group'),
    );
  }

  static Word _word(_JsonObject json) {
    final word = json.named('word ${json.string('id')}');

    return Word(
      id: word.string('id'),
      serbian: word.string('serbian'),
      translation: word.string('translation'),
      frequencyRank: word.integer('rank'),
      partOfSpeech: word.enumValue(PartOfSpeech.values, 'pos'),
      gender: word.enumValue(Gender.values, 'gender'),
      aspect: word.enumValue(Aspect.values, 'aspect'),
      aspectPairId: word.optionalString('pair'),
      firstPerson: word.optionalString('firstPerson'),
      stressIndex: word.optionalInteger('stress'),
      forms: formsFromJson(word.value<List<Object?>?>('forms')),
      examples: examplesFromJson(word.value<List<Object?>?>('examples')),
      imageAsset: word.optionalString('image'),
      isFalseFriend: word.flag('falseFriend'),
      isTranslationUnverified: word.flag('unverified'),
      categoryIds: word.strings('categories'),
    );
  }

  static FormTable _formTable(_JsonObject json) => FormTable(
    title: json.string('title'),
    columns: json.strings('columns'),
    rows: [
      for (final row in json.objects('rows'))
        FormRow(label: row.string('label'), values: row.strings('values')),
    ],
  );
}

/// A decoded JSON object with typed, strict accessors.
class _JsonObject {
  new(this._json, this._context);

  factory from(Object? value, String context) {
    if (value is Map<String, Object?>) return _JsonObject(value, context);

    throw FormatException('$context: expected a JSON object');
  }

  final Map<String, Object?> _json;

  final String _context;

  /// Objects of a JSON list; `null` is an empty list.
  static List<_JsonObject> list(Object? value, String context) {
    if (value == null) return const [];
    if (value is! List<Object?>) {
      throw FormatException('$context: expected a JSON list');
    }

    return [for (final item in value) _JsonObject.from(item, context)];
  }

  /// The same object, named [context] in error messages.
  _JsonObject named(String context) => _JsonObject(_json, context);

  T value<T>(String key) {
    final value = _json[key];
    if (value is T) return value;

    throw FormatException('$_context: "$key" must be $T, got $value');
  }

  String string(String key) => value<String>(key);

  String? optionalString(String key) => value<String?>(key);

  int integer(String key) => value<int>(key);

  int? optionalInteger(String key) => value<int?>(key);

  /// A boolean that is `false` when absent.
  bool flag(String key) => value<bool?>(key) ?? false;

  T? enumValue<T extends Enum>(List<T> values, String key) {
    final name = optionalString(key);
    if (name == null) return null;

    return values.asNameMap()[name] ??
        (throw FormatException('$_context: unknown "$key" value "$name"'));
  }

  List<String> strings(String key) => [
    for (final item in value<List<Object?>?>(key) ?? const [])
      _string(item, key),
  ];

  String _string(Object? item, String key) {
    if (item is String) return item;

    throw FormatException('$_context: "$key" must hold strings, got $item');
  }

  List<_JsonObject> objects(String key) =>
      list(value<Object?>(key), '$_context.$key');

  Map<String, String> stringMap(String field) {
    final map = value<Map<String, Object?>?>(field) ?? const {};

    return {
      for (final MapEntry(:key, :value) in map.entries)
        key: value is String
            ? value
            : throw FormatException(
                '$_context: "$field.$key" must be a string',
              ),
    };
  }
}
