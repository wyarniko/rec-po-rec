import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/features/settings/radio_rows.dart';
import 'package:rec_po_rec/features/settings/setting_option.dart';

/// A setting with a few short options side by side: a tap changes it in
/// place, without a dialog. With a large font the options become radio
/// rows.
class InlineChoice<T> extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
    this.note,
    super.key,
  });

  /// Font scale up to which short labels fit side by side.
  static const double _segmentsScale = 1.2;

  static const _labelSize = 14.0;

  final String title;

  /// A value that is not offered leaves every segment unselected.
  final T value;

  final List<SettingOption<T>> options;

  /// `null` disables the choice.
  final ValueChanged<T>? onChanged;

  /// What the current value means, under the segments.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final scale =
        MediaQuery.textScalerOf(context).scale(_labelSize) / _labelSize;
    final explanation = note;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Line(
          title,
          top: 12,
          style: Theme.of(context).textTheme.bodyLarge,
          enabled: onChanged != null,
        ),
        if (scale > _segmentsScale)
          RadioRows(options: options, value: value, onChanged: onChanged)
        else
          _segments(),
        if (explanation != null)
          _Line(
            explanation,
            top: 8,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _segments() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    child: _Segments(
      label: title,
      options: options,
      value: value,
      onChanged: onChanged,
    ),
  );
}

class _Line extends StatelessWidget {
  const new(
    this.text, {
    required this.top,
    required this.style,
    this.enabled = true,
  });

  final String text;

  final double top;

  final TextStyle? style;

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).disabledColor;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, top, 16, 0),
      child: Text(text, style: enabled ? style : style?.copyWith(color: muted)),
    );
  }
}

class _Segments<T> extends StatelessWidget {
  const new({
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  static const _style = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size.fromHeight(48)),
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 4)),
    textStyle: WidgetStatePropertyAll(
      TextStyle(
        fontFamily: AppTheme.uiFontFamily,
        fontSize: InlineChoice._labelSize,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  final String label;

  final List<SettingOption<T>> options;

  final T value;

  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;

    return Semantics(
      container: true,
      label: label,
      child: SegmentedButton<T>(
        segments: [
          for (final option in options)
            ButtonSegment(
              value: option.value,
              label: Text(option.label, maxLines: 1),
            ),
        ],
        selected: {value},
        showSelectedIcon: false,
        style: _style,
        onSelectionChanged: change == null
            ? null
            : (values) => change(values.first),
      ),
    );
  }
}
