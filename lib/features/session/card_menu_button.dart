import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/session/error_report_dialog.dart';

/// «⋮» of a session card: «Пометить ошибку» and «Открыть в словаре».
class CardMenuButton extends StatelessWidget {
  const new({required this.word, super.key});

  final Word word;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_CardAction>(
      tooltip: 'Ещё действия',
      icon: const Icon(Icons.more_vert),
      onSelected: (action) => unawaited(_run(context, action)),
      itemBuilder: (context) => [
        for (final action in _CardAction.values)
          PopupMenuItem(
            value: action,
            child: Row(
              spacing: 12,
              children: [
                Icon(action.icon),
                Flexible(child: Text(action.label)),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _run(BuildContext context, _CardAction action) =>
      switch (action) {
        _CardAction.report => _report(context),
        _CardAction.open => openWordDetails(context, word.id),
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

enum _CardAction {
  report('Пометить ошибку', Icons.flag_outlined),
  open('Открыть в словаре', Icons.menu_book_outlined);

  new(this.label, this.icon);

  final String label;

  final IconData icon;
}
