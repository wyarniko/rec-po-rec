import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_user_content.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/dictionary/category_chooser.dart';
import 'package:rec_po_rec/features/dictionary/confirm_dialog.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';
import 'package:rec_po_rec/features/dictionary/russian_plural.dart';

/// Actions over several words picked in a list. Each tells how many words
/// it touched, with «Отменить» where it can be taken back.
class WordPickActions {
  const new({
    required this.store,
    required this.messenger,
    required this.wordIds,
  });

  final AppStore store;

  final ScaffoldMessengerState messenger;

  final Set<String> wordIds;

  /// «Начать учить»: only new and familiar words move.
  Future<void> startLearning() async {
    final ids = [...wordIds.where(store.canStartLearning)];
    final undo = await store.startLearningWords(ids);
    _tell(
      'Начали учить ${RussianPlural.words(ids.length)}',
      undo: () => store.applyUndo(undo),
    );
  }

  /// «Уже знаю»: only new words become familiar.
  Future<void> markKnown() async {
    final ids = [
      for (final id in wordIds)
        if (store.stateOf(id) == LearningState.newWord) id,
    ];
    final undo = await store.markWordsKnown(ids);
    _tell(
      'В знакомых: ${RussianPlural.words(ids.length)}',
      undo: () => store.applyUndo(undo),
    );
  }

  /// Asks for a category; returns whether the words were added.
  Future<bool> addToCategory(BuildContext context) async {
    final categoryId = await CategoryChooser.pick(context);
    if (categoryId == null) return false;
    await store.addToCategory(wordIds, categoryId);
    final title = store.catalog.categoryById(categoryId)?.title;
    _tell('Добавлено в «$title»: ${RussianPlural.words(wordIds.length)}');

    return true;
  }

  /// Asks and hides built-in words; returns whether they were hidden.
  Future<bool> hide(BuildContext context) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Скрыть ${RussianPlural.words(wordIds.length)}?',
      message:
          'Они исчезнут из словаря, занятий и статистики. Вернуть их можно '
          'в «Скрытых словах».',
      confirmLabel: 'Скрыть',
    );
    if (!confirmed) return false;
    await store.hideWords(wordIds);
    _tell(
      'Скрыто: ${RussianPlural.words(wordIds.length)}',
      undo: () => store.restoreWords(wordIds),
    );

    return true;
  }

  void _tell(String text, {Future<void> Function()? undo}) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          // Undo is offered for a while, not until it is dismissed.
          persist: false,
          action: undo == null
              ? null
              : SnackBarAction(
                  label: 'Отменить',
                  onPressed: () => unawaited(undo()),
                ),
        ),
      );
  }
}
