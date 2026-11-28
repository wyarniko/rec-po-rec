import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/model/example.dart';

/// The user's change to a built-in word. It survives dictionary updates and
/// wins over the shipped version; "вернуть исходное" deletes it.
@immutable
class WordEdit {
  const new({
    required this.wordId,
    this.translation,
    this.examples,
    this.imagePath,
  });

  final String wordId;

  /// Replaces the shipped translation when set.
  final String? translation;

  /// Replaces the shipped examples when set.
  final List<Example>? examples;

  /// Replaces the shipped photo when set.
  final String? imagePath;
}

/// A word marked with "пометить ошибку".
@immutable
class ErrorReport {
  const new({required this.wordId, required this.at, this.comment});

  final String wordId;

  final DateTime at;

  final String? comment;
}
