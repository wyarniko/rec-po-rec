import 'package:flutter/material.dart';

/// Heading of a tab screen: «Статистика», «Настройки», «Словарь». Every tab
/// starts with a bar of the same height and side padding; [trailing] holds
/// the tab's own actions, such as a ⋮ menu.
class ScreenTitle extends StatelessWidget {
  const new(this.title, {this.trailing, super.key});

  /// Height of the heading bar, the same on every tab.
  static const double height = 72;

  final String title;

  /// Actions at the end of the bar.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final actions = trailing;

    return SizedBox(
      height: height,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: 20,
          end: actions == null ? 20 : 8,
        ),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
            ),
            ?actions,
          ],
        ),
      ),
    );
  }
}
