import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// Small label at the top of a session card: the category of a word
/// (outlined) or «Повторение N» ([filled]).
class CardLabel extends StatelessWidget {
  const new(this.text, {this.filled = false, this.icon, super.key});

  final String text;

  final bool filled;

  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = filled ? scheme.onPrimaryContainer : scheme.onSurfaceVariant;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: filled ? scheme.primaryContainer : null,
        border: filled
            ? null
            : Border.all(color: AppPalette.of(context).outline),
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        child: _LabelText(text: text, icon: icon, color: color),
      ),
    );
  }
}

class _LabelText extends StatelessWidget {
  const new({required this.text, required this.icon, required this.color});

  final String text;

  final IconData? icon;

  final Color color;

  @override
  Widget build(BuildContext context) {
    final mark = icon;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        if (mark != null) Icon(mark, size: 16, color: color),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
