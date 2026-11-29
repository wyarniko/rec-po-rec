import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// Color of a word state in the statistics bar and legend.
///
/// The colors differ in lightness, not only in hue: from the faint «Новое»
/// to the strong «Освоено» (light theme: L* 87, 71, 58, 40, 29). They are
/// derived from theme tokens until the palette gets its own state tokens:
/// «Заучивается» and «На повторении» are the swipe and accent colors
/// moved toward the card surface, «Освоено» the «знаю» color moved toward
/// the text color.
Color wordStateColor(BuildContext context, LearningState state) {
  final scheme = Theme.of(context).colorScheme;
  final palette = AppPalette.of(context);
  final faint = scheme.surfaceContainerLowest;
  final colors = {
    LearningState.newWord: scheme.outlineVariant,
    LearningState.familiar: scheme.outline,
    LearningState.learning: Color.lerp(palette.dontKnow, faint, 0.25)!,
    LearningState.reviewing: Color.lerp(scheme.primary, faint, 0.15)!,
    LearningState.mastered: Color.lerp(palette.know, scheme.onSurface, 0.4)!,
  };

  return colors[state]!;
}
