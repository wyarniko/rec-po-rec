import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/browse/browse_setup_screen.dart';
import 'package:rec_po_rec/features/dictionary/all_words_screen.dart';
import 'package:rec_po_rec/features/dictionary/category_words_screen.dart';
import 'package:rec_po_rec/features/dictionary/error_reports_screen.dart';
import 'package:rec_po_rec/features/dictionary/hidden_words_screen.dart';
import 'package:rec_po_rec/features/dictionary/import_screen.dart';
import 'package:rec_po_rec/features/dictionary/pick_categories_screen.dart';
import 'package:rec_po_rec/features/dictionary/word_details_screen.dart';
import 'package:rec_po_rec/features/dictionary/word_editor_screen.dart';
import 'package:rec_po_rec/features/dictionary/word_search_screen.dart';

/// Opens the card of a word.
Future<void> openWordDetails(BuildContext context, String wordId) =>
    _push(context, WordDetailsScreen(wordId: wordId));

/// Opens the editor of an own word, or of a built-in word with [wordId].
/// Without [wordId] it adds an own word to «Свои слова».
Future<void> openWordEditor(BuildContext context, {String? wordId}) {
  final word = wordId == null
      ? null
      : AppStoreScope.read(context).catalog.wordById(wordId);

  return _push(context, WordEditorScreen(word: word));
}

/// Opens the list of words marked with «пометить ошибку».
Future<void> openErrorReports(BuildContext context) =>
    _push(context, const ErrorReportsScreen());

/// Opens the setup of «Пролистать», with [states] and [categoryIds] ticked
/// when given.
Future<void> openBrowseSetup(
  BuildContext context, {
  Set<LearningState>? states,
  Set<String>? categoryIds,
}) =>
    _push(context, BrowseSetupScreen(states: states, categoryIds: categoryIds));

/// Adds an own word, starting from [serbian] and [categoryId] («Свои слова»
/// when `null`).
Future<void> openNewWord(
  BuildContext context, {
  String serbian = '',
  String? categoryId,
}) => _push(
  context,
  WordEditorScreen(initialSerbian: serbian, categoryId: categoryId),
);

/// Opens the dictionary search, at first only in [categoryId] when given.
Future<void> openWordSearch(BuildContext context, {String? categoryId}) =>
    _push(context, WordSearchScreen(categoryId: categoryId));

/// Opens «Все слова», at first only those in [state] when given.
Future<void> openAllWords(BuildContext context, {LearningState? state}) =>
    _push(context, AllWordsScreen(state: state));

/// Opens «Что учить»: the choice of categories new words come from.
Future<void> openPickCategories(BuildContext context) =>
    _push(context, const PickCategoriesScreen());

/// Opens the words of a category.
Future<void> openCategoryWords(BuildContext context, String categoryId) =>
    _push(context, CategoryWordsScreen(categoryId: categoryId));

/// Replaces the current screen with the words of a category.
Future<void> replaceWithCategoryWords(
  BuildContext context,
  String categoryId,
) => Navigator.of(context).pushReplacement(
  MaterialPageRoute<void>(
    builder: (_) => CategoryWordsScreen(categoryId: categoryId),
  ),
);

/// Opens the import of words from a CSV or TXT file.
Future<void> openImport(BuildContext context) =>
    _push(context, const ImportScreen());

/// Opens the built-in words the person deleted, to bring them back.
Future<void> openHiddenWords(BuildContext context) =>
    _push(context, const HiddenWordsScreen());

Future<void> _push(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
