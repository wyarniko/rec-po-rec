import 'dart:math';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/features/session/answer_input.dart';
import 'package:rec_po_rec/features/session/session_card_sheet.dart';

/// Content of a session card while the answer is typed: the [cover] takes
/// the room left above the keyboard by the answer [input], so every button
/// is in view without scrolling (`docs/product/learning.md`,
/// «Заучивание»). Only a screen too low for the input itself scrolls.
class TypingCardBody extends StatelessWidget {
  const new({required this.cover, required this.input, super.key});

  static const EdgeInsets _inputPadding = EdgeInsets.fromLTRB(12, 10, 12, 12);

  /// Room for the word over the input, at any text size.
  static const double _minCover = 50;

  /// The field with the buttons and the error under the field, at the
  /// normal text size.
  static const double _inputHeight = 140;
  static const double _errorHeight = 22;

  final Widget cover;

  final AnswerInput input;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(10) / 10;
    final inputHeight =
        _inputHeight + (input.wrongAttempts > 0 ? _errorHeight : 0);
    final minHeight = _minCover + inputHeight * max(1, textScale);

    return SessionCardSheet(
      builder: (constraints) => SingleChildScrollView(
        child: SizedBox(
          height: max(constraints.maxHeight, minHeight),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(child: cover),
              Padding(padding: _inputPadding, child: input),
            ],
          ),
        ),
      ),
    );
  }
}
