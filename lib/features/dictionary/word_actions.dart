import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/app_store_user_content.dart';
import 'package:rec_po_rec/app/photo_storage_scope.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/dictionary/confirm_dialog.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';
import 'package:rec_po_rec/features/dictionary/error_report_dialog.dart';
import 'package:rec_po_rec/features/dictionary/word_action.dart';

/// Runs the actions of a word card: its buttons and its «⋮» menu.
abstract final class WordActions {
  static const Map<WordAction, Future<void> Function(BuildContext, Word)>
  _handlers = {
    WordAction.report: _report,
    WordAction.edit: _edit,
    WordAction.revert: _revert,
    WordAction.delete: _delete,
    WordAction.hide: _delete,
  };

  static Future<void> run(BuildContext context, Word word, WordAction action) =>
      _handlers[action]!(context, word);

  static Future<void> _report(BuildContext context, Word word) async {
    final store = AppStoreScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final comment = await ErrorReportDialog.show(
      context,
      initialComment: store.errorReportOf(word.id)?.comment,
    );
    if (comment == null) return;
    await store.reportError(
      ErrorReport(
        wordId: word.id,
        at: store.now(),
        comment: comment.isEmpty ? null : comment,
      ),
    );
    messenger.showSnackBar(
      const SnackBar(content: Text('Ошибка помечена. Список — в меню словаря')),
    );
  }

  static Future<void> _edit(BuildContext context, Word word) =>
      openWordEditor(context, wordId: word.id);

  /// «Вернуть исходное»; the person's own photo of the word is deleted.
  static Future<void> _revert(BuildContext context, Word word) async {
    final store = AppStoreScope.read(context);
    final photos = PhotoStorageScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await store.revertEdit(word.id);
    await photos.delete(word.imageAsset);
    messenger.showSnackBar(
      const SnackBar(content: Text('Вернули исходный вариант слова')),
    );
  }

  /// Deletes an own word with its photo or hides a built-in one, then
  /// leaves its card. A hidden word keeps its photo: it can come back.
  static Future<void> _delete(BuildContext context, Word word) async {
    final store = AppStoreScope.read(context);
    final photos = PhotoStorageScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    if (!await _confirmDelete(context, word)) return;
    await store.deleteWord(word.id);
    if (word.isCustom) await photos.delete(word.imageAsset);
    navigator.pop();
    messenger.showSnackBar(_deleted(store, word));
  }

  static Future<bool> _confirmDelete(BuildContext context, Word word) {
    final own = word.isCustom;

    return ConfirmDialog.show(
      context,
      title: own ? 'Удалить слово?' : 'Скрыть слово?',
      message: own
          ? 'Слово «${word.serbian}» и его прогресс будут удалены.'
          : 'Слово «${word.serbian}» пропадёт из списков и сессий. Вернуть '
                'его можно в меню словаря: «Скрытые слова».',
      confirmLabel: own ? 'Удалить' : 'Скрыть',
    );
  }

  /// «Слово удалено», or «Слово скрыто» with «Вернуть».
  static SnackBar _deleted(AppStore store, Word word) => word.isCustom
      ? const SnackBar(content: Text('Слово удалено'))
      : SnackBar(
          content: const Text('Слово скрыто'),
          action: SnackBarAction(
            label: 'Вернуть',
            onPressed: () => store.restoreWord(word.id),
          ),
        );
}
