import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// «Пометить ошибку»: confirms the mark with an optional comment
/// (`docs/product/dictionary.md`, «Пометить ошибку»).
class ErrorReportDialog extends StatefulWidget {
  const new({required this.word, super.key});

  final Word word;

  /// The comment, empty when none was written; `null` when cancelled.
  static Future<String?> show(BuildContext context, Word word) =>
      showDialog<String>(
        context: context,
        builder: (context) => ErrorReportDialog(word: word),
      );

  @override
  State<ErrorReportDialog> createState() => _ErrorReportDialogState();
}

class _ErrorReportDialogState extends State<ErrorReportDialog> {
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final word = widget.word;

    return AlertDialog(
      title: const Text('Пометить ошибку'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Text('${word.serbian} — ${word.translation}'),
          TextField(
            controller: _comment,
            autofocus: true,
            minLines: 1,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Что не так',
              helperText: 'Необязательно',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: _cancel, child: const Text('Отмена')),
        FilledButton(onPressed: _confirm, child: const Text('Пометить')),
      ],
    );
  }

  void _cancel() => Navigator.of(context).pop();

  void _confirm() => Navigator.of(context).pop(_comment.text.trim());
}
