import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/widgets/empty_state.dart';
import 'package:rec_po_rec/domain/learning/session_tab.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/session/category_picker_sheet.dart';
import 'package:rec_po_rec/features/session/session_controller.dart';
import 'package:rec_po_rec/features/session/wait_text.dart';

/// An empty part of the session. It says what comes next and offers one
/// action that has something behind it: «Новых слов нет» leads to the
/// reviews waiting or to more categories; «Повторять пока нечего» says when
/// the next words come and offers new words if there are any, or a look
/// through the dictionary.
class SessionEmptyView extends StatelessWidget {
  const new({required this.controller, super.key});

  final SessionController controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: switch (controller.tab) {
              SessionTab.newWords => _NoNewWords(controller: controller),
              SessionTab.review => _NothingToReview(controller: controller),
            },
          ),
        ),
      ),
    );
  }
}

class _NoNewWords extends StatelessWidget {
  const new({required this.controller});

  final SessionController controller;

  @override
  Widget build(BuildContext context) {
    final reviews = controller.reviewsWaiting;
    if (reviews > 0) {
      return EmptyState(
        icon: Icons.task_alt,
        title: 'Новых слов нет',
        message:
            'Все слова выбранных категорий уже отобраны. Пока можно '
            'повторить слова, которые пришли на повторение.',
        actionLabel: 'К повторению · $reviews',
        onAction: controller.takeReviews,
      );
    }

    return EmptyState(
      icon: Icons.task_alt,
      title: 'Новых слов нет',
      message:
          'Все слова выбранных категорий уже отобраны. Выберите ещё '
          'категории — и продолжим.',
      actionLabel: 'Выбрать категории',
      onAction: () => unawaited(_pickCategories(context)),
    );
  }

  Future<void> _pickCategories(BuildContext context) async {
    final store = controller.store;
    final picked = await CategoryPickerSheet.show(
      context,
      catalog: store.catalog,
      selected: store.settings.selectedCategoryIds,
    );
    if (picked == null) return;
    // The store takes new settings at once and saves them after.
    final saving = store.updateSettings(
      store.settings.copyWith(selectedCategoryIds: picked),
    );
    controller.reloadNewWords();
    await saving;
  }
}

class _NothingToReview extends StatelessWidget {
  const new({required this.controller});

  final SessionController controller;

  @override
  Widget build(BuildContext context) {
    final message = _message();
    if (controller.canTakeNewWords) {
      return EmptyState(
        icon: Icons.schedule,
        title: 'Повторять пока нечего',
        message: '$message Пока можно взять новые слова.',
        actionLabel: 'Взять новые слова',
        onAction: controller.takeNewWords,
      );
    }

    return EmptyState(
      icon: Icons.schedule,
      title: 'Повторять пока нечего',
      message: '$message Новых слов в выбранных категориях тоже нет.',
      actionLabel: 'Пролистать слова',
      onAction: () => unawaited(openBrowseSetup(context)),
    );
  }

  String _message() {
    final done = controller.recalledCount > 0
        ? 'Всё, что пришло на повторение, вы уже вспомнили. '
        : '';
    final next = controller.nextDueAt();
    if (next == null) {
      return '$doneСлова придут сюда, когда вы их запомните.';
    }
    final now = controller.store.now();
    final clock = clockText(next, now: now);
    final when = clock == null ? '' : ' — $clock';

    return '$doneСледующие слова появятся через '
        '${waitText(next.difference(now))}$when.';
  }
}
