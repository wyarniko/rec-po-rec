import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/widgets/special_letters_bar.dart';
import 'package:rec_po_rec/domain/script/input_script.dart';

/// Special letters above the keyboard for the answer field [controller]:
/// Latin or Cyrillic by the first letter typed, [fallback] before it
/// (`docs/product/dictionary.md`, «Ввод ответа»). A tap puts the letter at
/// the cursor without closing the keyboard.
class InputLettersBar extends StatelessWidget {
  const new({
    required this.controller,
    this.fallback = InputScript.latin,
    super.key,
  });

  final TextEditingController controller;

  final InputScript fallback;

  @override
  Widget build(BuildContext context) {
    return TextFieldTapRegion(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: ValueListenableBuilder(
          valueListenable: controller,
          builder: (context, value, _) => SpecialLettersBar(
            letters: _lettersFor(value.text),
            onLetter: _insert,
          ),
        ),
      ),
    );
  }

  List<String> _lettersFor(String text) {
    final typed = detectInputScript(text);
    final script = typed == InputScript.unknown ? fallback : typed;

    return script == InputScript.cyrillic
        ? SpecialLettersBar.cyrillic
        : SpecialLettersBar.latin;
  }

  void _insert(String letter) {
    final value = controller.value;
    final selection = value.selection.isValid
        ? value.selection
        : TextSelection.collapsed(offset: value.text.length);
    controller.value = TextEditingValue(
      text: value.text.replaceRange(selection.start, selection.end, letter),
      selection: TextSelection.collapsed(
        offset: selection.start + letter.length,
      ),
    );
  }
}
