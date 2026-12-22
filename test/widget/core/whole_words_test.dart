import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/widgets/whole_words.dart';

Future<Size> _sizeOf(WidgetTester tester, String text) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: WholeWords(
          width: 100,
          child: Text(text, style: const TextStyle(fontSize: 20, height: 1)),
        ),
      ),
    ),
  );

  return tester.getSize(find.byType(WholeWords));
}

// Each letter of the test font is a square of the font size.
void main() {
  testWidgets('keeps the width while every word fits', (tester) async {
    expect(await _sizeOf(tester, 'aaaa bbbb'), const Size(100, 40));
  });

  testWidgets('grows to the longest word instead of breaking it', (
    tester,
  ) async {
    expect(await _sizeOf(tester, 'aaaaaaaa bbbb'), const Size(160, 40));
  });
}
