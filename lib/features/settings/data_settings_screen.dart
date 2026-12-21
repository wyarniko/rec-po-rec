import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/features/settings/settings_page.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';
import 'package:rec_po_rec/features/settings/speech_cache_tile.dart';
import 'package:rec_po_rec/features/shell/caption_text.dart';
import 'package:rec_po_rec/features/shell/info_note.dart';
import 'package:rec_po_rec/features/shell/panel.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';
import 'package:rec_po_rec/features/stats/word_state_counts.dart';

/// «Данные»: the speech kept on the device and, apart from it, resetting
/// all progress.
class DataSettingsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsPage(
      title: 'Данные',
      children: [
        SettingsSection(
          title: 'На телефоне',
          children: [SpeechCacheTile(speech: SpeechScope.of(context))],
        ),
        const InfoNote(
          'Помеченные ошибки и скрытые слова — в «Словаре», под кнопкой '
          '«Ещё».',
        ),
        const SizedBox(height: 28),
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: CaptionText('Прогресс'),
        ),
        const _ResetPanel(),
      ],
    );
  }
}

/// What the reset touches, and «Сбросить весь прогресс» after a
/// confirmation.
class _ResetPanel extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final started = WordStateCounts.fromStore(AppStoreScope.of(context))
        .started;
    final error = Theme.of(context).colorScheme.error;

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text(
            started == 0
                ? 'Начатых слов пока нет — сбрасывать нечего.'
                : 'Начато ${wordsText(started)}: после сброса они снова станут '
                      'новыми. История занятий и серия останутся.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          OutlinedButton.icon(
            onPressed: started == 0
                ? null
                : () => unawaited(_confirmReset(context)),
            style: OutlinedButton.styleFrom(
              foregroundColor: error,
              side: started == 0 ? null : BorderSide(color: error),
            ),
            icon: const Icon(Icons.restart_alt),
            label: const Text('Сбросить весь прогресс'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final store = AppStoreScope.read(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => const _ResetDialog(),
    );
    if (confirmed != true) return;
    await store.resetAllProgress();
    messenger?.showSnackBar(const SnackBar(content: Text('Прогресс сброшен')));
  }
}

class _ResetDialog extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);

    return AlertDialog(
      title: const Text('Сбросить весь прогресс?'),
      content: const Text(
        'Все слова снова станут новыми: заучивание и повторения начнутся '
        'заново. Отменить сброс нельзя.',
      ),
      actions: [
        TextButton(
          onPressed: () => navigator.pop(false),
          child: const Text('Отмена'),
        ),
        TextButton(
          onPressed: () => navigator.pop(true),
          style: TextButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
          child: const Text('Сбросить'),
        ),
      ],
    );
  }
}
