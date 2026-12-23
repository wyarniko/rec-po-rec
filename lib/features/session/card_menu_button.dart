import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/session/error_report_dialog.dart';

/// «⋮» of a session card: «Пометить ошибку» and «Открыть в словаре». On a
/// closed card in learning and review the ways to answer come first, with
/// the one in use ticked.
class CardMenuButton extends StatelessWidget {
  const new({required this.word, this.mode, this.onMode, super.key});

  final Word word;

  /// The way to answer in use; `null` until one is chosen, which means
  /// recalling silently.
  final AnswerMode? mode;

  /// `null` leaves the ways to answer out of the menu.
  final ValueChanged<AnswerMode>? onMode;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<VoidCallback>(
      tooltip: 'Ещё действия',
      icon: const Icon(Icons.more_vert),
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        if (onMode case final choose?) ...[
          for (final way in AnswerMode.values) _modeItem(way, choose),
          const PopupMenuDivider(),
        ],
        PopupMenuItem(
          value: () => unawaited(_report(context)),
          child: const _Item('Пометить ошибку', icon: Icons.flag_outlined),
        ),
        PopupMenuItem(
          value: () => unawaited(openWordDetails(context, word.id)),
          child: const _Item(
            'Открыть в словаре',
            icon: Icons.menu_book_outlined,
          ),
        ),
      ],
    );
  }

  PopupMenuEntry<VoidCallback> _modeItem(
    AnswerMode way,
    ValueChanged<AnswerMode> choose,
  ) {
    final used = way == (mode ?? AnswerMode.reveal);

    return PopupMenuItem(
      value: () => choose(way),
      child: Semantics(
        checked: used,
        inMutuallyExclusiveGroup: true,
        child: _Item(_labelOf(way), icon: used ? Icons.check : null),
      ),
    );
  }

  static String _labelOf(AnswerMode way) => switch (way) {
    AnswerMode.typing => 'Писать ответ',
    AnswerMode.choices => 'Выбирать из четырёх',
    AnswerMode.reveal => 'Вспоминать про себя',
  };

  Future<void> _report(BuildContext context) async {
    final store = AppStoreScope.read(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final comment = await ErrorReportDialog.show(context, word);
    if (comment == null) return;
    unawaited(
      store.reportError(
        ErrorReport(
          wordId: word.id,
          at: store.now(),
          comment: comment.isEmpty ? null : comment,
        ),
      ),
    );
    messenger?.showSnackBar(const SnackBar(content: Text('Ошибка помечена')));
  }
}

class _Item extends StatelessWidget {
  const new(this.label, {required this.icon});

  final String label;

  /// `null` leaves its place empty.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        Icon(icon),
        Flexible(child: Text(label)),
      ],
    );
  }
}
