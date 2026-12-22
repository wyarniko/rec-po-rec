import 'dart:io';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';

/// Photo of a word from an asset or a file, cropped to [borderRadius].
///
/// A [path] starting with [assetPrefix] is an asset; anything else is a file
/// (a user's own photo). The photo is decoded at the width it is laid out
/// at, not at the size of the file. A photo that is not in the image cache
/// yet fades in over a placeholder, so a new card never flashes. Without a
/// path, or when the photo cannot be read, nothing is drawn.
class WordImage extends StatelessWidget {
  const new({
    required this.path,
    this.height = 180,
    this.borderRadius = corners,
    this.semanticLabel,
    super.key,
  });

  static const assetPrefix = 'assets/';

  /// Corners of a photo inside a card.
  static const corners = BorderRadius.all(Radius.circular(20));

  /// How long a photo that was not in the cache takes to appear.
  static const fadeDuration = Duration(milliseconds: 180);

  /// `Word.imageAsset`.
  final String? path;

  final double height;

  final BorderRadius borderRadius;

  /// What the photo shows, for screen readers; `null` hides the photo from
  /// them.
  final String? semanticLabel;

  /// Whether [path] is a shipped asset rather than a file.
  static bool isAsset(String path) => path.startsWith(assetPrefix);

  @override
  Widget build(BuildContext context) {
    final source = path;
    if (source == null || source.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) => ClipRRect(
        borderRadius: borderRadius,
        child: Image(
          // A new photo starts its own fade instead of reusing the old one.
          key: ValueKey(source),
          image: _provider(source, _cacheWidth(context, constraints)),
          width: double.infinity,
          height: height,
          fit: BoxFit.cover,
          semanticLabel: semanticLabel,
          excludeFromSemantics: semanticLabel == null,
          frameBuilder: (_, image, frame, synchronous) => synchronous
              ? image
              : _Appearing(shown: frame != null, child: image),
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }

  /// Physical pixels across the photo; `null` when the width is unbounded.
  static int? _cacheWidth(BuildContext context, BoxConstraints constraints) {
    final width = constraints.maxWidth;
    if (!width.isFinite) return null;

    return (width * MediaQuery.devicePixelRatioOf(context)).round();
  }

  static ImageProvider<Object> _provider(String source, int? cacheWidth) =>
      ResizeImage.resizeIfNeeded(
        cacheWidth,
        null,
        isAsset(source) ? AssetImage(source) : FileImage(File(source)),
      );
}

/// The placeholder, and the photo fading in over it once decoded.
class _Appearing extends StatelessWidget {
  const new({required this.shown, required this.child});

  /// The first frame of the photo is ready.
  final bool shown;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppPalette.of(context).surface2,
      child: AnimatedOpacity(
        opacity: shown ? 1 : 0,
        duration: WordImage.fadeDuration,
        curve: Curves.easeOut,
        child: child,
      ),
    );
  }
}
