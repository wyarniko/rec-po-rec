import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/settings/change_settings.dart';
import 'package:rec_po_rec/features/settings/radio_rows.dart';
import 'package:rec_po_rec/features/settings/setting_options.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';

/// «Что вспоминать»: one choice for learning and review, and with «На
/// повторении — иначе» a second one for review alone.
class DirectionSettings extends StatefulWidget {
  const new({super.key});

  @override
  State<DirectionSettings> createState() => _DirectionSettingsState();
}

class _DirectionSettingsState extends State<DirectionSettings> {
  /// The switch was turned on while both directions are still the same.
  var _split = false;

  @override
  Widget build(BuildContext context) {
    final settings = AppStoreScope.of(context).settings;
    final split =
        _split || settings.reviewDirection != settings.learningDirection;

    return SettingsSection(
      title: 'Что вспоминать',
      children: [
        RadioRows<DirectionMode>(
          options: SettingOptions.direction,
          value: settings.learningDirection,
          onChanged: (mode) => _setLearning(mode, alsoReview: !split),
        ),
        SwitchListTile(
          title: const Text('На повторении — иначе'),
          subtitle: Text(
            split
                ? 'Выше — для заучивания, ниже — для повторения'
                : 'Сейчас одинаково при заучивании и на повторении',
          ),
          value: split,
          onChanged: _setSplit,
        ),
        if (split)
          RadioRows<DirectionMode>(
            options: SettingOptions.direction,
            value: settings.reviewDirection,
            onChanged: _setReview,
          ),
      ],
    );
  }

  void _setLearning(DirectionMode mode, {required bool alsoReview}) {
    // Picking the same direction in both lists does not fold the second.
    setState(() => _split = !alsoReview);
    changeSettings(
      context,
      (old) => old.copyWith(
        learningDirection: mode,
        reviewDirection: alsoReview ? mode : null,
      ),
    );
  }

  void _setReview(DirectionMode mode) {
    setState(() => _split = true);
    changeSettings(context, (old) => old.copyWith(reviewDirection: mode));
  }

  void _setSplit(bool split) {
    setState(() => _split = split);
    if (split) return;
    changeSettings(
      context,
      (old) => old.copyWith(reviewDirection: old.learningDirection),
    );
  }
}
