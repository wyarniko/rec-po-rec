import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// Small label at the top of a session card: the category of a word
/// (outlined), or a status such as «2-й раз · прошло 3 ч» in the colors of
/// its word [state], without a border.
class CardLabel extends StatelessWidget {
  const new(this.text, {this.state, this.icon, super.key});

  final String text;

  /// Word state the label speaks of; `null` for an outlined label.
  final LearningState? state;

  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final status = state;
    final colors = WordStateColors.of(context);
    final color = status == null
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : colors.foregroundOf(status);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: status == null ? null : colors.containerOf(status),
        border: status == null
            ? Border.all(color: AppPalette.of(context).outline)
            : null,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
                ?.copyWith(color: color, letterSpacing: 0),
          ),
        ),
      ],
    );
  }
}
