import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

/// «Данные»: words marked with «пометить ошибку» and resetting all
/// progress.
class DataSettings extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final reports = AppStoreScope.of(context).errorReports.length;

    return SettingsSection(
      title: 'Данные',
      children: [
        ListTile(
          minTileHeight: 64,
          title: const Text('Помеченные ошибки'),
          subtitle: Text(reports == 0 ? 'Пока нет' : wordsText(reports)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => unawaited(openErrorReports(context)),
        ),
        const _ResetTile(),
      ],
    );
  }
}

/// «Сбросить весь прогресс» after a confirmation.
class _ResetTile extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;

    return ListTile(
      minTileHeight: 64,
      title: Text('Сбросить весь прогресс', style: TextStyle(color: error)),
      subtitle: const Text('Все слова снова станут новыми'),
      onTap: () => unawaited(_confirmReset(context)),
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
