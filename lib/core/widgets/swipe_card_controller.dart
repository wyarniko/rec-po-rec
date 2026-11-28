part of 'swipe_card.dart';

/// Swipes a [SwipeCard] from code: the answer buttons and undo.
///
/// Pass it to `SwipeCard(controller: ...)`. While no card is attached, the
/// calls do nothing.
class SwipeCardController {
  _SwipeCardState? _state;

  bool get isAttached => _state != null;

  /// Flies the card away to [side] as if it was swiped, then calls
  /// `onSwiped`. When `canSwipe` forbids the side, the card only nudges
  /// towards it and `onBlocked` is called.
  Future<void> swipe(SwipeSide side) async {
    await _state?._swipe(side);
  }

  /// Brings the card in from [side] back to the centre: the undo of a
  /// swipe to that side. Show the returned card first, then call this.
  Future<void> returnFrom(SwipeSide side) async {
    await _state?._returnFrom(side);
  }

  void _detach(_SwipeCardState state) {
    if (_state == state) _state = null;
  }
}
