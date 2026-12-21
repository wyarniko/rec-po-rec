import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';
import 'package:rec_po_rec/features/dictionary/menu_row.dart';
import 'package:rec_po_rec/features/dictionary/word_pick_actions.dart';

/// What can be done with the [picked] words of a list: «Начать учить»,
/// «Уже знаю», and a menu with the rest.
class WordPickBar extends StatelessWidget {
  const new({required this.picked, required this.onDone, super.key});

  final Set<String> picked;

  /// Called after an action, to stop picking.
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final canStart = picked.any(store.canStartLearning);
    final canKnow = picked.any((id) => _isNew(store, id));
    final actions = WordPickActions(
      store: store,
      messenger: ScaffoldMessenger.of(context),
      wordIds: picked,
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 8, 12),
        child: Row(
          spacing: 8,
          children: [
            Expanded(
              child: _PickButton(
                label: 'Начать учить',
                filled: true,
                onPressed: canStart ? () => _run(actions.startLearning) : null,
              ),
            ),
            Expanded(
              child: _PickButton(
                label: 'Уже знаю',
                filled: false,
                onPressed: canKnow ? () => _run(actions.markKnown) : null,
              ),
            ),
            _MoreMenu(picked: picked, actions: actions, onDone: onDone),
          ],
        ),
      ),
    );
  }

  /// The bar goes away at once; the snackbar tells how it went.
  void _run(Future<void> Function() action) {
    unawaited(action());
    onDone();
  }

  static bool _isNew(AppStore store, String wordId) =>
      store.stateOf(wordId) == LearningState.newWord;
}

class _PickButton extends StatelessWidget {
  const new({
    required this.label,
    required this.filled,
    required this.onPressed,
  });

  static const _style = ButtonStyle(
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
  );

  final String label;

  final bool filled;

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    // The label shrinks at a large font size rather than wraps.
    final text = FittedBox(fit: BoxFit.scaleDown, child: Text(label));

    return filled
        ? FilledButton(onPressed: onPressed, style: _style, child: text)
        : FilledButton.tonal(
            onPressed: onPressed,
            style: _style.merge(AppTheme.tonal(context)),
            child: text,
          );
  }
}

enum _More { addToCategory, hide }

class _MoreMenu extends StatelessWidget {
  const new({
    required this.picked,
    required this.actions,
    required this.onDone,
  });

  final Set<String> picked;

  final WordPickActions actions;

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final catalog = AppStoreScope.of(context).catalog;
    // An own word is deleted for good, one by one from its card.
    final canHide = picked.every(
      (id) => !(catalog.wordById(id)?.isCustom ?? true),
    );

    return PopupMenuButton<_More>(
      tooltip: 'Ещё',
      enabled: picked.isNotEmpty,
      onSelected: (choice) => _run(context, choice),
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: _More.addToCategory,
          child: MenuRow(
            icon: Icons.create_new_folder_outlined,
            label: 'Добавить в категорию',
          ),
        ),
        if (canHide)
          const PopupMenuItem(
            value: _More.hide,
            child: MenuRow(
              icon: Icons.visibility_off_outlined,
              label: 'Скрыть из словаря',
            ),
          ),
      ],
    );
  }

  Future<void> _run(BuildContext context, _More choice) async {
    final done = switch (choice) {
      _More.addToCategory => actions.addToCategory(context),
      _More.hide => actions.hide(context),
    };
    if (await done) onDone();
  }
}
