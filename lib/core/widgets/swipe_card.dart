import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/card_surface.dart';

part 'swipe_card_controller.dart';

/// Makes [child] a card that follows the finger horizontally.
///
/// While dragged, the card tilts slightly and takes the tint of the side it
/// moves to, with the meaning of that side ([leftLabel] or [rightLabel]).
/// Released past [threshold] of its width, or flung faster than
/// [flingVelocity], it flies away and [onSwiped] reports the side; otherwise
/// it springs back. A fling back towards the centre cancels the swipe.
///
/// Speed (ADR 0001, decision 2): the drag never rebuilds [child]. The
/// position lives in an [AnimationController]; only the transform and the
/// tint rebuild on a frame, and [child] is painted once into its own
/// [RepaintBoundary].
///
/// [onSwiped] must show the next card synchronously: the card returns to the
/// centre right after the call.
class SwipeCard extends StatefulWidget {
  const new({
    required this.child,
    required this.leftLabel,
    required this.rightLabel,
    required this.onSwiped,
    this.controller,
    this.enabled = true,
    this.canSwipe,
    this.onBlocked,
    this.inverted = false,
    this.borderRadius = CardSurface.borderRadius,
    super.key,
  });

  /// Share of the card width past which a released card is swiped.
  static const double threshold = 0.3;

  /// Release speed, in logical pixels per second, that swipes the card
  /// whatever the distance.
  static const double flingVelocity = 900;

  final Widget child;

  /// Meaning of the left swipe, shown on the tint, for example «знаю».
  final String leftLabel;

  /// Meaning of the right swipe, for example «не знаю».
  final String rightLabel;

  final ValueChanged<SwipeSide> onSwiped;

  /// Swipes the card from code: buttons and undo.
  final SwipeCardController? controller;

  /// When `false`, the card ignores drags (the answer field is open); the
  /// [controller] still works.
  final bool enabled;

  /// Whether the card may leave to a side. A forbidden swipe returns the
  /// card and calls [onBlocked]. `null` allows both sides.
  final bool Function(SwipeSide side)? canSwipe;

  final ValueChanged<SwipeSide>? onBlocked;

  /// Swipe meanings are swapped in the settings: «знаю» is on the right, so
  /// the right side takes the `know` tint.
  final bool inverted;

  /// Corners of the tint; match the shape of [child].
  final BorderRadius borderRadius;

  @override
  State<SwipeCard> createState() => _SwipeCardState();
}

/// Physical side a card leaves to; the screen decides what it means.
enum SwipeSide {
  left(-1),
  right(1);

  new(this.sign);

  /// Direction of the side on the horizontal axis.
  final double sign;
}

class _SwipeCardState extends State<SwipeCard>
    with SingleTickerProviderStateMixin {
  /// Position of a card that has flown away, in card widths.
  static const double _flyDistance = 1.5;

  /// How far a forbidden programmatic swipe moves the card.
  static const double _nudgeDistance = 0.08;

  static const _flyDuration = Duration(milliseconds: 240);

  static const _nudgeDuration = Duration(milliseconds: 90);

  static final _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 400,
    ratio: 0.8,
  );

  AnimationController? _positionOrNull;

  /// The card flies away, nudges or returns; drags wait for the end.
  bool _busy = false;

  /// Horizontal offset of the card as a share of its width; negative is
  /// left.
  AnimationController get _position =>
      _positionOrNull ??= AnimationController.unbounded(vsync: this);

  double get _width => math.max(context.size?.width ?? 0, 1);

  @override
  void initState() {
    super.initState();
    widget.controller?._state = this;
  }

  @override
  void didUpdateWidget(SwipeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) _moveTo(oldWidget);
    // A drag cut short by disabling the card ends without a callback.
    if (oldWidget.enabled && !widget.enabled) _onDragCancel();
  }

  /// Moves the controller binding from [oldWidget] to the current widget.
  void _moveTo(SwipeCard oldWidget) {
    oldWidget.controller?._detach(this);
    widget.controller?._state = this;
  }

  @override
  void dispose() {
    widget.controller?._detach(this);
    _positionOrNull?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled;

    return RepaintBoundary(
      child: GestureDetector(
        onHorizontalDragStart: enabled ? _onDragStart : null,
        onHorizontalDragUpdate: enabled ? _onDragUpdate : null,
        onHorizontalDragEnd: enabled ? _onDragEnd : null,
        onHorizontalDragCancel: enabled ? _onDragCancel : null,
        child: _SwipeFrame(
          position: _position,
          overlay: _SwipeTint(
            position: _position,
            leftLabel: widget.leftLabel,
            rightLabel: widget.rightLabel,
            inverted: widget.inverted,
            borderRadius: widget.borderRadius,
          ),
          child: RepaintBoundary(child: widget.child),
        ),
      ),
    );
  }

  void _onDragStart(DragStartDetails details) {
    if (!_busy) _position.stop();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_busy) return;
    _position.value += details.delta.dx / _width;
  }

  void _onDragEnd(DragEndDetails details) {
    if (_busy) return;
    final pixels = details.velocity.pixelsPerSecond.dx;
    final side = _releaseSide(pixels);
    if (side == null) {
      _settle(pixels / _width);
    } else {
      _release(side, pixels);
    }
  }

  void _onDragCancel() {
    if (!_busy && _position.value != 0) _settle(0);
  }

  /// Side a released card leaves to, or `null` when it returns. A fling
  /// against the way the card was moved cancels the swipe.
  SwipeSide? _releaseSide(double pixelsPerSecond) {
    final share = _position.value;
    if (pixelsPerSecond.abs() >= SwipeCard.flingVelocity) {
      return share * pixelsPerSecond < 0 ? null : _sideOf(pixelsPerSecond);
    }

    return share.abs() >= SwipeCard.threshold ? _sideOf(share) : null;
  }

  void _release(SwipeSide side, double pixelsPerSecond) {
    if (_allows(side)) {
      unawaited(_flyOut(side));

      return;
    }
    _settle(pixelsPerSecond / _width);
    widget.onBlocked?.call(side);
  }

  SwipeSide _sideOf(double value) =>
      value < 0 ? SwipeSide.left : SwipeSide.right;

  bool _allows(SwipeSide side) => widget.canSwipe?.call(side) ?? true;

  /// Springs the card back to the centre; [velocity] is in card widths per
  /// second.
  void _settle(double velocity) {
    final simulation = SpringSimulation(
      _spring,
      _position.value,
      0,
      velocity,
      snapToEnd: true,
    );
    _position.animateWith(simulation);
  }

  Future<void> _flyOut(SwipeSide side) async {
    _busy = true;
    await _position.animateTo(
      side.sign * _flyDistance,
      duration: _flyDuration,
      curve: Curves.easeOut,
    );
    _busy = false;
    if (!mounted) return;
    widget.onSwiped(side);
    _position.value = 0;
  }

  Future<void> _swipe(SwipeSide side) async {
    if (_busy) return;
    if (_allows(side)) {
      await _flyOut(side);
    } else {
      widget.onBlocked?.call(side);
      await _nudge(side);
    }
  }

  /// Moves the card a little towards a forbidden [side] and back.
  Future<void> _nudge(SwipeSide side) async {
    _busy = true;
    await _position.animateTo(
      side.sign * _nudgeDistance,
      duration: _nudgeDuration,
      curve: Curves.easeOut,
    );
    _busy = false;
    if (mounted) _settle(0);
  }

  /// Brings the card in from [side]; drags wait for the end, so the future
  /// always completes.
  Future<void> _returnFrom(SwipeSide side) async {
    if (_busy) return;
    _busy = true;
    _position.value = side.sign * _flyDistance;
    await _position.animateWith(
      SpringSimulation(_spring, _position.value, 0, 0, snapToEnd: true),
    );
    _busy = false;
  }
}

/// Moves and tilts the card; rebuilds on every frame of the position.
class _SwipeFrame extends AnimatedWidget {
  const new({
    required this.position,
    required this.overlay,
    required this.child,
  }) : super(listenable: position);

  /// Tilt of a card moved by its whole width, in radians.
  static const double _maxAngle = 0.2;

  final Animation<double> position;

  final Widget overlay;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final share = position.value;

    return FractionalTranslation(
      translation: Offset(share, 0),
      child: Transform.rotate(
        angle: share * _maxAngle,
        child: Stack(
          children: [
            child,
            Positioned.fill(child: IgnorePointer(child: overlay)),
          ],
        ),
      ),
    );
  }
}

/// Tint of the side the card moves to, with the meaning of the swipe.
class _SwipeTint extends AnimatedWidget {
  const new({
    required this.position,
    required this.leftLabel,
    required this.rightLabel,
    required this.inverted,
    required this.borderRadius,
  }) : super(listenable: position);

  /// Opacity of the tint at the threshold.
  static const double _maxOpacity = 0.85;

  final Animation<double> position;

  final String leftLabel;

  final String rightLabel;

  final bool inverted;

  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final share = position.value;
    final strength = (share.abs() / SwipeCard.threshold).clamp(0, 1).toDouble();
    if (strength == 0) return const SizedBox.shrink();
    final toLeft = share < 0;
    final (color, background) = _colors(
      AppPalette.of(context),
      know: toLeft != inverted,
    );

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: background.withValues(alpha: strength * _maxOpacity),
        shape: RoundedSuperellipseBorder(borderRadius: borderRadius),
      ),
      child: Center(
        child: Text(
          toLeft ? leftLabel : rightLabel,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: color.withValues(alpha: strength)),
        ),
      ),
    );
  }

  (Color, Color) _colors(AppPalette palette, {required bool know}) => know
      ? (palette.know, palette.knowContainer)
      : (palette.dontKnow, palette.dontKnowContainer);
}
