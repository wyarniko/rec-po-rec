import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/features/settings/choice_dialog.dart';
import 'package:rec_po_rec/features/settings/setting_option.dart';

/// A setting with a value from a list: shows the current value under the
/// title and opens a [ChoiceDialog] on tap.
class ChoiceSettingTile<T> extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
    this.describe,
    super.key,
  });

  final String title;

  final T value;

  final List<SettingOption<T>> options;

  /// Called with a value other than the current one.
  final ValueChanged<T> onChanged;

  /// The line under the title for the current value; the label of its
  /// option by default.
  final String Function(T value)? describe;

  @override
  Widget build(BuildContext context) {
    final current = options.where((option) => option.value == value);
    final subtitle = describe?.call(value) ?? current.firstOrNull?.label;

    return ListTile(
      minTileHeight: 64,
      title: Text(title),
      subtitle: Text(subtitle ?? '$value'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => unawaited(_choose(context)),
    );
  }

  Future<void> _choose(BuildContext context) async {
    final chosen = await ChoiceDialog.show<T>(
      context,
      title: title,
      options: options,
      selected: value,
    );
    if (chosen != null && chosen.value != value) onChanged(chosen.value);
  }
}
