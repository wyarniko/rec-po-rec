import 'package:flutter/foundation.dart';

/// One value of a setting chosen from a list, with its label and an
/// optional explanation.
@immutable
class SettingOption<T> {
  const new(this.value, this.label, {this.description});

  final T value;

  final String label;

  final String? description;
}
