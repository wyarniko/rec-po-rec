import 'package:flutter/foundation.dart';

/// A Serbian sentence with its Russian translation.
@immutable
class Example {
  const new({required this.serbian, required this.russian});

  /// Sentence in Latin script.
  final String serbian;

  final String russian;

  @override
  bool operator ==(Object other) =>
      other is Example && other.serbian == serbian && other.russian == russian;

  @override
  int get hashCode => Object.hash(serbian, russian);
}
