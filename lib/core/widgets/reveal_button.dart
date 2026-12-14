import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// Wide tonal button that opens a card: an eye, [title] and what opens in
/// [subtitle] — «Показать перевод · перевод, картинка и примеры».
class RevealButton extends StatelessWidget {
  const new({
    required this.title,
    required this.subtitle,
    required this.onPressed,
    super.key,
  });

  static final ButtonStyle _style = FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(64),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
  );

  final String title;

  final String subtitle;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: onPressed,
      style: _style.merge(AppTheme.tonal(context)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 12,
        children: [
          const Icon(Icons.visibility_outlined, size: 24),
          Flexible(
            child: _Texts(title: title, subtitle: subtitle),
          ),
        ],
      ),
    );
  }
}

class _Texts extends StatelessWidget {
  const new({required this.title, required this.subtitle});

  final String title;

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSecondaryContainer;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        Text(
          subtitle,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}
