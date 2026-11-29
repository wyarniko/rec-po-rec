import 'package:flutter/widgets.dart';
import 'package:rec_po_rec/domain/model/example.dart';

/// Text of one example in the word editor: the sentence and its
/// translation.
class ExampleControllers {
  new();

  factory of(Example example) => ExampleControllers()
    ..serbian.text = example.serbian
    ..russian.text = example.russian;

  final serbian = TextEditingController();

  final russian = TextEditingController();

  /// The example as typed.
  Example get example => Example(serbian: serbian.text, russian: russian.text);

  void dispose() {
    serbian.dispose();
    russian.dispose();
  }
}
