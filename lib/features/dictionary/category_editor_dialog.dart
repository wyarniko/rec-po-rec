import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/features/dictionary/category_icons.dart';

/// Title and icon of an own category, as the person entered them.
typedef CategoryDraft = ({String title, String iconName});

/// Name and icon of a new own category, or of one being renamed.
class CategoryEditorDialog extends StatefulWidget {
  const new({this.category, super.key});

  /// The category being renamed; `null` creates one.
  final Category? category;

  /// The entered title and icon; `null` when the person cancelled.
  static Future<CategoryDraft?> show(
    BuildContext context, {
    Category? category,
  }) => showDialog<CategoryDraft>(
    context: context,
    builder: (context) => CategoryEditorDialog(category: category),
  );

  @override
  State<CategoryEditorDialog> createState() => _CategoryEditorDialogState();
}

class _CategoryEditorDialogState extends State<CategoryEditorDialog> {
  final _title = TextEditingController();

  String _iconName = CategoryIcons.defaultName;

  @override
  void initState() {
    super.initState();
    _title.text = widget.category?.title ?? '';
    _iconName = widget.category?.iconName ?? CategoryIcons.defaultName;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.category == null;

    return AlertDialog(
      title: Text(isNew ? 'Новая категория' : 'Переименовать категорию'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            _TitleField(controller: _title, onSubmitted: _save),
            Text('Значок', style: Theme.of(context).textTheme.labelLarge),
            _IconChoice(selected: _iconName, onSelected: _selectIcon),
          ],
        ),
      ),
      actions: [
        const _CancelButton(),
        ListenableBuilder(
          listenable: _title,
          builder: (context, _) => TextButton(
            onPressed: _title.text.trim().isEmpty ? null : _save,
            child: Text(isNew ? 'Создать' : 'Сохранить'),
          ),
        ),
      ],
    );
  }

  void _selectIcon(String name) => setState(() => _iconName = name);

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    Navigator.of(context)
        .pop<CategoryDraft>((title: title, iconName: _iconName));
  }
}

class _TitleField extends StatelessWidget {
  const new({required this.controller, required this.onSubmitted});

  final TextEditingController controller;

  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: true,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(labelText: 'Название'),
      onSubmitted: (_) => onSubmitted(),
    );
  }
}

class _CancelButton extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => Navigator.of(context).pop(),
      child: const Text('Отмена'),
    );
  }
}

class _IconChoice extends StatelessWidget {
  const new({required this.selected, required this.onSelected});

  final String selected;

  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final MapEntry(key: name, value: option)
            in CategoryIcons.all.entries)
          IconButton(
            isSelected: name == selected,
            onPressed: () => onSelected(name),
            icon: Icon(option.icon),
            tooltip: option.label,
            style: IconButton.styleFrom(
              backgroundColor: name == selected
                  ? Theme.of(context).colorScheme.primaryContainer
                  : null,
            ),
          ),
      ],
    );
  }
}
