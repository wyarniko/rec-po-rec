import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/session/script_text.dart';
import 'package:rec_po_rec/features/session/session_controller.dart';
import 'package:rec_po_rec/features/session/swipe_labels.dart';

/// What the last grade recorded, with its undo: «voda — начать учить ·
/// Отменить». Screen readers hear it as it changes.
class LastActionBar extends StatelessWidget {
  const new({
    required this.swipe,
    required this.script,
    required this.onUndo,
    super.key,
  });

  final LastSwipe swipe;

  /// Script of the Serbian word.
  final ScriptMode script;

  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppPalette.of(context).surface2,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: 14, right: 4),
          child: Row(
            spacing: 8,
            children: [
              Icon(Icons.check, size: 18, color: muted),
              Expanded(
                child: _Summary(swipe: swipe, script: script),
              ),
              TextButton(onPressed: onUndo, child: const Text('Отменить')),
            ],
          ),
        ),
      ),
    );
  }
}

/// «voda — начать учить».
class _Summary extends StatelessWidget {
  const new({required this.swipe, required this.script});

  final LastSwipe swipe;

  final ScriptMode script;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = swipe.card;
    final done = SwipeLabels.of(
      card.phase,
      inverted: false,
    ).doneOf(knew: swipe.knew);

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: inScript(card.form?.form ?? card.word.serbian, script),
            style: TextStyle(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          TextSpan(text: ' — $done'),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
