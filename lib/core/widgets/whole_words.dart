import 'dart:math';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lays [child] out [width] wide, or as wide as its longest word when that
/// is wider, so a word never breaks in the middle. Meant for a `FittedBox`,
/// which then scales the whole text down.
class WholeWords extends SingleChildRenderObjectWidget {
  const new({required this.width, required super.child, super.key});

  final double width;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderWholeWords(width);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderWholeWords renderObject,
  ) => renderObject.width = width;
}

/// Render object of [WholeWords].
class RenderWholeWords extends RenderProxyBox {
  new(this._width);

  double _width;

  double get width => _width;

  set width(double value) {
    if (value == _width) return;
    _width = value;
    markNeedsLayout();
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      child?.getDryLayout(_constraintsOf(child!)) ?? constraints.smallest;

  @override
  void performLayout() {
    final box = child;
    if (box == null) {
      size = constraints.smallest;
    } else {
      box.layout(_constraintsOf(box), parentUsesSize: true);
      size = box.size;
    }
  }

  BoxConstraints _constraintsOf(RenderBox box) => BoxConstraints.tightFor(
    width: max(_width, box.getMinIntrinsicWidth(double.infinity)),
  );
}
