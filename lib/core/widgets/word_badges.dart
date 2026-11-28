import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// Marks of a word: «Ложный друг» and «Перевод не проверен». Draws nothing
/// when the word has neither.
class WordBadges extends StatelessWidget {
  const new({
    this.falseFriend = false,
    this.translationUnverified = false,
    super.key,
  });

  /// The word is a false friend: `Word.isFalseFriend`.
  final bool falseFriend;

  /// The translation is unverified: `Word.isTranslationUnverified`.
  final bool translationUnverified;

  @override
  Widget build(BuildContext context) {
    if (!falseFriend && !translationUnverified) return const SizedBox.shrink();
    final palette = AppPalette.of(context);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (falseFriend)
          _Badge(
            label: 'Ложный друг',
            color: palette.falseFriend,
            background: palette.falseFriendContainer,
          ),
        if (translationUnverified)
          _Badge(
            label: 'Перевод не проверен',
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            border: palette.outline,
          ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const new({
    required this.label,
    required this.color,
    this.background,
    this.border,
  });

  final String label;

  final Color color;

  final Color? background;

  final Color? border;

  @override
  Widget build(BuildContext context) {
    final outline = border;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        border: outline == null ? null : Border.all(color: outline),
        borderRadius: const BorderRadius.all(Radius.circular(10)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: color),
        ),
      ),
    );
  }
}
