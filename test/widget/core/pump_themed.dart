import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// Shows [child] on a screen of the app's light theme.
Future<void> pumpThemed(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(child: child),
        ),
      ),
    ),
  );
}

/// The span of a `Text.rich` showing [text] whose style matches [test].
TextSpan styledSpan(
  WidgetTester tester,
  String text,
  bool Function(TextStyle style) test,
) {
  final root = tester.widget<Text>(find.text(text)).textSpan! as TextSpan;

  return root.children!.whereType<TextSpan>().singleWhere(
    (span) => span.style != null && test(span.style!),
  );
}
