import 'package:flutter/material.dart';

/// Opens the card of a word. Placeholder until task 07 replaces it; keep
/// the signatures of all functions in this file.
Future<void> openWordDetails(BuildContext context, String wordId) =>
    _placeholder(context, 'Карточка слова');

/// Opens the editor of an own word, or of a built-in word with [wordId].
Future<void> openWordEditor(BuildContext context, {String? wordId}) =>
    _placeholder(context, 'Своё слово');

/// Opens the list of words marked with «пометить ошибку».
Future<void> openErrorReports(BuildContext context) =>
    _placeholder(context, 'Помеченные ошибки');

/// Opens the setup of «Пролистать».
Future<void> openBrowseSetup(BuildContext context) =>
    _placeholder(context, 'Пролистать');

Future<void> _placeholder(BuildContext context, String title) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => Scaffold(appBar: AppBar(title: Text(title))),
    ),
  );
}
