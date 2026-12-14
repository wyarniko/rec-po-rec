import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// «Назад» and «Дальше» under the cards of «Пролистать», so that the next
/// card is not behind a hidden swipe (UX audit, B1). On the first card
/// «Назад» is off; on the last one «Дальше» becomes «Готово».
class BrowseStepBar extends StatelessWidget {
  const new({
    required this.index,
    required this.count,
    required this.onBack,
    required this.onNext,
    super.key,
  });

  /// «Дальше» of the size and text of the outlined «Назад».
  static const _nextStyle = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(64, 48)),
    textStyle: WidgetStatePropertyAll(
      TextStyle(
        fontFamily: AppTheme.uiFontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  /// The card shown, from 0.
  final int index;

  final int count;

  final VoidCallback onBack;

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final last = index >= count - 1;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: index > 0 ? onBack : null,
                icon: const Icon(Icons.arrow_back),
                label: const Text('Назад'),
              ),
            ),
            Expanded(
              child: FilledButton.tonalIcon(
                onPressed: onNext,
                icon: Icon(last ? Icons.check : Icons.arrow_forward),
                iconAlignment: IconAlignment.end,
                label: Text(last ? 'Готово' : 'Дальше'),
                style: _nextStyle.merge(AppTheme.tonal(context)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
