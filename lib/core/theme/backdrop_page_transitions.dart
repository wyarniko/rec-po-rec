import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/widgets/app_backdrop.dart';

/// Android page transitions with the [AppBackdrop] under every page.
///
/// Scaffolds are clear so glass can show the backdrop; each page carries a
/// backdrop of its own, so during a transition the page underneath never
/// shows through the one on top.
class BackdropPageTransitions extends PageTransitionsBuilder {
  const new();

  static const _platform = PredictiveBackPageTransitionsBuilder();

  @override
  Duration get transitionDuration => _platform.transitionDuration;

  @override
  Duration get reverseTransitionDuration => _platform.reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      _platform.delegatedTransition;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return _platform.buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      RepaintBoundary(child: AppBackdrop(child: child)),
    );
  }
}
