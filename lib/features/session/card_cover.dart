import 'dart:math';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/widgets/glass_surface.dart';
import 'package:rec_po_rec/core/widgets/whole_words.dart';
import 'package:rec_po_rec/core/widgets/word_image.dart';

/// Upper part of a card while the answer is typed: the [photo] from edge to
/// edge with the [caption] over its lower part, or the caption alone in the
/// middle. The caption shrinks when it does not fit, so it never pushes the
/// answer under the keyboard.
class CardCover extends StatelessWidget {
  const new({
    required this.caption,
    required this.menu,
    this.photo,
    this.speech,
    super.key,
  });

  /// Tallest photo to the width of the card: without the keyboard the photo
  /// is not stretched over the whole card.
  static const double _tallest = 0.9;

  /// `Word.imageAsset`; `null` when there is no photo to show.
  final String? photo;

  /// What to recall.
  final Widget caption;

  /// «⋮» in the top right corner.
  final Widget menu;

  /// The speech button in the top left corner; `null` without one.
  final Widget? speech;

  @override
  Widget build(BuildContext context) {
    final path = photo;
    final sound = speech;

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = path == null
            ? constraints.maxHeight
            : min(constraints.maxHeight, constraints.maxWidth * _tallest);

        return SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (path == null)
                _PlainCover(caption: caption)
              else
                _PhotoCover(path: path, height: height, caption: caption),
              if (sound != null)
                Positioned(
                  left: 8,
                  top: 8,
                  child: _Corner(onPhoto: path != null, child: sound),
                ),
              Positioned(
                right: 8,
                top: 8,
                child: _Corner(onPhoto: path != null, child: menu),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The caption in the middle, under the corner buttons.
class _PlainCover extends StatelessWidget {
  const new({required this.caption});

  final Widget caption;

  @override
  Widget build(BuildContext context) {
    final tint = Theme.of(context).colorScheme.secondaryContainer;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tint.withValues(alpha: 0.5), tint.withValues(alpha: 0)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 44, 16, 0),
        child: Center(child: _Shrinking(child: caption)),
      ),
    );
  }
}

/// The photo fading into the card under the caption.
class _PhotoCover extends StatelessWidget {
  const new({required this.path, required this.height, required this.caption});

  /// The photo fades over this much above the caption.
  static const double _fade = 40;

  final String path;

  final double height;

  final Widget caption;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Ends a pixel above the scrim: its edge would show through.
        Positioned.fill(
          bottom: 1,
          child: WordImage(
            path: path,
            height: height,
            borderRadius: BorderRadius.zero,
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: CustomPaint(
            painter: _ScrimPainter(
              color: Theme.of(context).colorScheme.surfaceContainerLowest,
              fade: _fade,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, _fade, 16, 0),
              child: Align(
                alignment: Alignment.bottomLeft,
                heightFactor: 1,
                child: _Shrinking(child: caption),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The color of the card over the lower part of the photo: clear at the
/// top, dense enough for text after [fade], solid over the last pixels, so
/// the photo has no edge.
class _ScrimPainter extends CustomPainter {
  const new({required this.color, required this.fade});

  static const double _underText = 0.8;

  static const double _solid = 4;

  final Color color;

  final double fade;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.height <= fade + _solid) return;
    final rect = Offset.zero & size;
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        color.withValues(alpha: 0),
        color.withValues(alpha: _underText),
        color,
      ],
      stops: [0, fade / size.height, 1 - _solid / size.height],
    );
    canvas.drawRect(rect, Paint()..shader = gradient.createShader(rect));
  }

  @override
  bool shouldRepaint(_ScrimPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.fade != fade;
}

/// Wraps [child] at the width given, then scales it down if it is too tall
/// or if a word is wider than that.
class _Shrinking extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        child: WholeWords(width: constraints.maxWidth, child: child),
      ),
    );
  }
}

/// A button in a corner of the cover: on glass over a photo.
class _Corner extends StatelessWidget {
  const new({required this.onPhoto, required this.child});

  static const double _density = 0.72;

  final bool onPhoto;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!onPhoto) return child;

    // The photo is still, so the glass goes without blur; a denser tint
    // keeps the icon readable on any photo.
    return GlassSurface(
      blur: false,
      elevated: false,
      tint: Theme.of(context).colorScheme.surfaceContainerLowest
          .withValues(alpha: _density),
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}
