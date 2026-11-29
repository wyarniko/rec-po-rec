import 'package:flutter/material.dart';

/// «Пометить ошибку» with an optional comment.
class ErrorReportDialog extends StatefulWidget {
  const new({this.initialComment, super.key});

  /// The comment of an earlier mark of the same word.
  final String? initialComment;

  /// The trimmed comment, empty when there is none; `null` when the person
  /// cancelled.
  static Future<String?> show(BuildContext context, {String? initialComment}) =>
      showDialog<String>(
        context: context,
        builder: (context) => ErrorReportDialog(initialComment: initialComment),
      );

  @override
  State<ErrorReportDialog> createState() => _ErrorReportDialogState();
}

class _ErrorReportDialogState extends State<ErrorReportDialog> {
  final _comment = TextEditingController();

  @override
  void initState() {
    super.initState();
    _comment.text = widget.initialComment ?? '';
  }

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Пометить ошибку'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          const Text(
            'Слово попадёт в список помеченных ошибок, его можно выгрузить '
            'файлом.',
          ),
          _CommentField(controller: _comment),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_comment.text.trim()),
          child: const Text('Пометить'),
        ),
      ],
    );
  }
}

class _CommentField extends StatelessWidget {
  const new({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: true,
      minLines: 1,
      maxLines: 4,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(
        labelText: 'Комментарий (необязательно)',
        hintText: 'Что не так',
      ),
    );
  }
}
