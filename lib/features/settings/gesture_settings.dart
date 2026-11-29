import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/features/settings/change_settings.dart';
import 'package:rec_po_rec/features/settings/settings_section.dart';

/// «Жесты»: «Куда смахивать «Знаю»», left or right
/// (`invertSwipes`); the grading buttons follow the swipes.
class GestureSettings extends StatelessWidget {
  const new({super.key});

  static const title = 'Куда смахивать «Знаю»';

  @override
  Widget build(BuildContext context) {
    return const SettingsSection(
      title: 'Жесты',
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(title),
              subtitle: Text('Кнопки под карточкой встанут на ту же сторону'),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: _SideChoice(),
            ),
          ],
        ),
      ],
    );
  }
}

/// «← Влево» and «Вправо →» as segments; the chosen one wears the «знаю»
/// colors.
class _SideChoice extends StatelessWidget {
  const new();

  /// The value is `invertSwipes`: «знаю» to the right.
  static const List<ButtonSegment<bool>> _sides = [
    ButtonSegment(
      value: false,
      label: Text('Влево'),
      icon: Icon(Icons.arrow_back),
    ),
    ButtonSegment(
      value: true,
      label: Text('Вправо'),
      icon: Icon(Icons.arrow_forward),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final inverted = AppStoreScope.of(context).settings.invertSwipes;
    final palette = AppPalette.of(context);

    return Semantics(
      label: GestureSettings.title,
      child: SegmentedButton<bool>(
        segments: _sides,
        selected: {inverted},
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: palette.knowContainer,
          selectedForegroundColor: palette.know,
          minimumSize: const Size.fromHeight(48),
        ),
        onSelectionChanged: (sides) => changeSettings(
          context,
          (old) => old.copyWith(invertSwipes: sides.first),
        ),
      ),
    );
  }
}
