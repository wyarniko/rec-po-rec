import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/shell/panel.dart';

/// «Пролистать» on the home screen: opens the setup of browsing cards
/// without grading.
class BrowseEntry extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Panel(
      bordered: true,
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () => unawaited(openBrowseSetup(context)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Row(
            spacing: 14,
            children: [
              const _IconBox(),
              const Expanded(child: _Texts()),
              Icon(
                Icons.chevron_right,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconBox extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 40,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppPalette.of(context).surface2,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
        ),
        child: Icon(
          Icons.style_outlined,
          size: 22,
          color: Theme.of(context).colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

class _Texts extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          'Пролистать',
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          'Просмотр карточек без оценки',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
