import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/features/settings/change_settings.dart';
import 'package:rec_po_rec/features/settings/inline_choice.dart';
import 'package:rec_po_rec/features/settings/setting_option.dart';

/// «Куда смахивать «Знаю»», left or right (`invertSwipes`), with a small
/// card between the two answers; the grading buttons follow the swipes.
class SwipeSideSetting extends StatelessWidget {
  const new({super.key});

  static const title = 'Куда смахивать «Знаю»';

  /// The value is `invertSwipes`: «знаю» to the right.
  static const List<SettingOption<bool>> _sides = [
    SettingOption(false, 'Влево'),
    SettingOption(true, 'Вправо'),
  ];

  @override
  Widget build(BuildContext context) {
    final inverted = AppStoreScope.of(context).settings.invertSwipes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InlineChoice<bool>(
          title: title,
          value: inverted,
          options: _sides,
          note: 'Кнопки под карточкой встанут на ту же сторону',
          onChanged: (inverted) => changeSettings(
            context,
            (old) => old.copyWith(invertSwipes: inverted),
          ),
        ),
        _Preview(knowOnRight: inverted),
      ],
    );
  }
}

/// «← Знаю», the card, «Не знаю →».
class _Preview extends StatelessWidget {
  const new({required this.knowOnRight});

  final bool knowOnRight;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Row(
          spacing: 10,
          children: [
            Expanded(child: _Answer(know: !knowOnRight, toRight: false)),
            const _TinyCard(),
            Expanded(child: _Answer(know: knowOnRight, toRight: true)),
          ],
        ),
      ),
    );
  }
}

class _Answer extends StatelessWidget {
  const new({required this.know, required this.toRight});

  final bool know;

  final bool toRight;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: know ? palette.knowContainer : palette.dontKnowContainer,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: _label(know ? palette.know : palette.dontKnow),
        ),
      ),
    );
  }

  Widget _label(Color color) => Row(
    spacing: 6,
    children: [
      if (!toRight) Icon(Icons.arrow_back, size: 18, color: color),
      Text(
        know ? 'Знаю' : 'Не знаю',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
      if (toRight) Icon(Icons.arrow_forward, size: 18, color: color),
    ],
  );
}

class _TinyCard extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: scheme.surfaceContainerLowest,
        shape: RoundedSuperellipseBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          side: BorderSide(color: AppPalette.of(context).outline),
        ),
      ),
      child: SizedBox(
        width: 44,
        height: 56,
        child: Icon(Icons.swipe_outlined, color: scheme.onSurfaceVariant),
      ),
    );
  }
}
