import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// Serbian text set as it is, in the Serbian font: a word in a short list.
class SerbianLabel extends StatelessWidget {
  const new(this.text, {this.fontSize = 18, super.key});

  final String text;

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: AppTheme.serbianFontFamily,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}
