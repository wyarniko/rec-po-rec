import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/features/settings/change_settings.dart';
import 'package:rec_po_rec/features/settings/inline_choice.dart';
import 'package:rec_po_rec/features/settings/setting_options.dart';
import 'package:rec_po_rec/features/shell/panel.dart';

/// «Цель дня», the setting changed most often: on the «Настройки» tab
/// itself.
class GoalSetting extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final goal = AppStoreScope.of(context).settings.dailyGoal;

    return Panel(
      padding: EdgeInsets.zero,
      child: InlineChoice<int>(
        title: 'Новых слов в день',
        value: goal,
        options: SettingOptions.dailyGoal,
        note: SettingOptions.goalNote(goal),
        onChanged: (goal) =>
            changeSettings(context, (old) => old.copyWith(dailyGoal: goal)),
      ),
    );
  }
}
