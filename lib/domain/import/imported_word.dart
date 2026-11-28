import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/model/example.dart';

/// A word read from an import file, before it becomes a user's word.
@immutable
class ImportedWord {
  const new({
    required this.line,
    required this.serbian,
    required this.translation,
    this.example,
  });

  /// 1-based line number in the file.
  final int line;

  /// Serbian text in Latin script, whatever script the file used.
  final String serbian;

  final String translation;

  /// The example from the third and fourth fields, its Serbian sentence in
  /// Latin script.
  final Example? example;

  @override
  bool operator ==(Object other) =>
      other is ImportedWord &&
      other.line == line &&
      other.serbian == serbian &&
      other.translation == translation &&
      other.example == example;

  @override
  int get hashCode => Object.hash(line, serbian, translation, example);

  @override
  String toString() => 'ImportedWord($line: $serbian — $translation)';
}
