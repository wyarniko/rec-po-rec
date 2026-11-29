import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/widgets/empty_state.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/learning/session_tab.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/session/category_picker_sheet.dart';
import 'package:rec_po_rec/features/session/session_controller.dart';
import 'package:rec_po_rec/features/session/wait_text.dart';

/// An empty session tab: «Новых слова нет» with the choice of categories,
/// or «Повторять пока нечего» with the time of the next review, «Взять
/// новые слова» and «Пролистать».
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
    if (controller.mode == SessionMode.review) {
      return EmptyState(
        title: 'В этой сессии — только повторение',
        message: 'Новые слова можно взять сюда же.',
        actionLabel: 'Взять новые слова',
        onAction: controller.takeNewWords,
      );
    }
    final reviews = controller.countOf(SessionTab.review);

    return EmptyState(
      icon: Icons.task_alt,
      title: 'Новых слов нет',
      message:
          'Все слова выбранных категорий уже отобраны. Выберите ещё '
          'категории — и продолжим.',
      actionLabel: 'Выбрать категории',
      onAction: () => unawaited(_pickCategories(context)),
      secondaryActionLabel: reviews > 0 ? 'К повторению · $reviews' : null,
      onSecondaryAction: () => controller.switchTab(SessionTab.review),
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
    final outside = controller.reviewsOutside;
    if (outside > 0) {
      return EmptyState(
        icon: Icons.replay,
        title: 'Ждут повторения: $outside',
        message: 'В эту сессию взяты только новые слова.',
        actionLabel: 'Начать повторение',
        onAction: controller.takeReviews,
      );
    }

    return EmptyState(
      icon: Icons.schedule,
      title: 'Повторять пока нечего',
      message: _message(),
      actionLabel: 'Взять новые слова',
      onAction: controller.takeNewWords,
      secondaryActionLabel: 'Пролистать',
      onSecondaryAction: () => unawaited(openBrowseSetup(context)),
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
