import 'package:flutter/material.dart';
import 'package:rec_po_rec/features/settings/setting_option.dart';

/// All options of a setting in view, one radio row each. A stored value
/// that is not offered leaves every row unchecked.
class RadioRows<T> extends StatelessWidget {
  const new({
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final List<SettingOption<T>> options;

  final T value;

  /// `null` disables the rows.
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final current = options.indexWhere((option) => option.value == value);

    return RadioGroup<int>(
      groupValue: current < 0 ? null : current,
      onChanged: _pick,
      child: Column(
        children: [
          for (final (index, option) in options.indexed)
            RadioListTile<int>(
              value: index,
              enabled: onChanged != null,
              contentPadding: const EdgeInsetsDirectional.only(
                start: 8,
                end: 16,
              ),
              title: Text(option.label),
              subtitle: switch (option.description) {
                final description? => Text(description),
                null => null,
              },
            ),
        ],
      ),
    );
  }

  void _pick(int? index) {
    if (index != null) onChanged?.call(options[index].value);
  }
}
