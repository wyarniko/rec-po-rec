import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';

/// A category in a list: its title over [subtitle] and an optional [bar],
/// and a chevron. The whole row opens the words of the category.
class CategoryRow extends StatelessWidget {
  const new({
    required this.category,
    required this.subtitle,
    this.icon,
    this.bar,
    this.trailing,
    super.key,
  });

  final Category category;

  final String subtitle;

  final IconData? icon;

  /// Progress under the texts.
  final Widget? bar;

  /// A status before the chevron.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sign = icon;

    return InkWell(
      onTap: () => openCategoryWords(context, category.id),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 12, 10),
          child: Row(
            spacing: 12,
            children: [
              if (sign != null) Icon(sign, color: scheme.onSurfaceVariant),
              Expanded(
                child: _Texts(
                  title: category.title,
                  subtitle: subtitle,
                  bar: bar,
                ),
              ),
              ?trailing,
              Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _Texts extends StatelessWidget {
  const new({required this.title, required this.subtitle, required this.bar});

  final String title;

  final String subtitle;

  final Widget? bar;

  @override
  Widget build(BuildContext context) {
    final progress = bar;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 2,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        MutedText(subtitle),
        if (progress != null)
          Padding(padding: const EdgeInsets.only(top: 4), child: progress),
      ],
    );
  }
}
