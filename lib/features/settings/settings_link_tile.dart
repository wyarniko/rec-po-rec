import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/icon_well.dart';

/// A row that opens [page]: an icon, a title and what is inside.
class SettingsLinkTile extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.page,
    this.warning = false,
    super.key,
  });

  final IconData icon;

  final String title;

  final String subtitle;

  final WidgetBuilder page;

  /// Something behind the row needs attention: the subtitle turns amber
  /// with a sign.
  final bool warning;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: 68,
      contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 12),
      leading: IconWell(icon),
      title: Text(title),
      subtitle: warning ? _Warning(subtitle) : Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () =>
          Navigator.of(context).push(MaterialPageRoute<void>(builder: page)),
    );
  }
}

class _Warning extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final color = AppPalette.of(context).falseFriend;

    return Row(
      spacing: 6,
      children: [
        Icon(Icons.warning_amber_rounded, size: 16, color: color),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
