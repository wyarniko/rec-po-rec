import 'dart:io';

import 'package:flutter/material.dart';

/// Photo of a word from an asset or a file, with rounded corners.
///
/// A [path] starting with [assetPrefix] is an asset; anything else is a file
/// (a user's own photo). Without a path, or when the photo cannot be read,
/// nothing is drawn.
class WordImage extends StatelessWidget {
  const new({
    required this.path,
    this.height = 180,
    this.semanticLabel,
    super.key,
  });

  static const assetPrefix = 'assets/';

  static const borderRadius = BorderRadius.all(Radius.circular(20));

  /// `Word.imageAsset`.
  final String? path;

  final double height;

  /// What the photo shows, for screen readers; `null` hides the photo from
  /// them.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final source = path;
    if (source == null || source.isEmpty) return const SizedBox.shrink();

    return ClipRRect(
      borderRadius: borderRadius,
      child: Image(
        image: _provider(source),
        width: double.infinity,
        height: height,
        fit: BoxFit.cover,
        semanticLabel: semanticLabel,
        excludeFromSemantics: semanticLabel == null,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
  }

  ImageProvider<Object> _provider(String source) =>
      source.startsWith(assetPrefix)
      ? AssetImage(source)
      : FileImage(File(source));
}
