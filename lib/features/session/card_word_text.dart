import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// A translation set large on a session card, in the card font.
class CardWordText extends StatelessWidget {
  const new(this.text, {this.fontSize = 40, super.key});

  final String text;

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: AppTheme.serbianFontFamily,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        height: 1.15,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}
