import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/word_image.dart';
import 'package:rec_po_rec/features/dictionary/dashed_outline.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';

/// The block «Картинка» of the word editor: without a photo, a dashed
/// button «Картинка из галереи»; with one, the photo, «Выбрать из
/// галереи» and «Убрать».
class WordPhotoField extends StatelessWidget {
  const new({
    required this.path,
    required this.onPick,
    this.onRemove,
    super.key,
  });

  /// The photo shown: the person's own photo or a shipped asset.
  final String? path;

  /// Opens the gallery; `null` while it is open.
  final VoidCallback? onPick;

  /// Takes the person's own photo away; `null` hides «Убрать».
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final photo = path;
    if (photo == null) return _EmptyPhoto(onPick: onPick);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        WordImage(path: photo, semanticLabel: 'Картинка'),
        _PhotoButtons(onPick: onPick, onRemove: onRemove),
      ],
    );
  }
}

/// «Картинка из галереи · Необязательно · поможет запомнить».
class _EmptyPhoto extends StatelessWidget {
  const new({required this.onPick});

  static const _radius = BorderRadius.all(Radius.circular(20));

  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);

    return DashedOutline(
      color: palette.outline,
      child: Material(
        color: palette.surface2,
        borderRadius: _radius,
        child: InkWell(
          onTap: onPick,
          borderRadius: _radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              spacing: 14,
              children: [
                Icon(
                  Icons.add_photo_alternate_outlined,
                  color: theme.colorScheme.primary,
                ),
                const Expanded(child: _EmptyPhotoText()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyPhotoText extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          'Картинка из галереи',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        MutedText('Необязательно · поможет запомнить'),
      ],
    );
  }
}

class _PhotoButtons extends StatelessWidget {
  const new({required this.onPick, required this.onRemove});

  final VoidCallback? onPick;

  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final remove = onRemove;

    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        OutlinedButton.icon(
          onPressed: onPick,
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('Выбрать из галереи'),
        ),
        if (remove != null)
          TextButton.icon(
            onPressed: remove,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Убрать'),
          ),
      ],
    );
  }
}
