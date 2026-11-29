import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/script/search_match.dart';

/// Text with one part on a soft plum background: the part of a word that
/// matched the search.
class HighlightedText extends StatelessWidget {
  const new(this.text, {this.range, this.style, super.key});

  final String text;

  /// The part to highlight; `null` or an empty range highlights nothing.
  final MatchRange? range;

  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = range;
    if (part == null) return Text(text, style: style);
    final start = part.start.clamp(0, text.length);
    final end = part.end.clamp(start, text.length);
    if (start >= end) return Text(text, style: style);
    final scheme = Theme.of(context).colorScheme;

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, start)),
          TextSpan(
            text: text.substring(start, end),
            style: TextStyle(
              backgroundColor: scheme.primaryContainer,
              color: scheme.onPrimaryContainer,
            ),
          ),
          TextSpan(text: text.substring(end)),
        ],
      ),
      style: style,
    );
  }
}
