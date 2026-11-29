import 'package:flutter/material.dart';
import 'package:rec_po_rec/features/settings/setting_option.dart';

/// Dialog with one radio button per option; a tap picks the option and
/// closes the dialog.
class ChoiceDialog<T> extends StatelessWidget {
  const new({
    required this.title,
    required this.options,
    required this.selected,
    super.key,
  });

  final String title;

  final List<SettingOption<T>> options;

  /// The current value; its option is checked.
  final T selected;

  /// Shows the dialog; completes with the picked option, or `null` when it
  /// was dismissed.
  static Future<SettingOption<T>?> show<T>(
    BuildContext context, {
    required String title,
    required List<SettingOption<T>> options,
    required T selected,
  }) {
    return showDialog<SettingOption<T>>(
      context: context,
      builder: (context) =>
          ChoiceDialog<T>(title: title, options: options, selected: selected),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = options.indexWhere((option) => option.value == selected);

    return SimpleDialog(
      title: Text(title),
      children: [
        RadioGroup<int>(
          groupValue: current < 0 ? null : current,
          onChanged: (index) => _pick(context, index),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, option) in options.indexed)
                RadioListTile<int>(
                  value: index,
                  title: Text(option.label),
                  subtitle: switch (option.description) {
                    final description? => Text(description),
                    null => null,
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  void _pick(BuildContext context, int? index) {
    if (index == null) return;
    Navigator.of(context).pop(options[index]);
  }
}
