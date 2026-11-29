import 'package:rec_po_rec/features/session/card_answer.dart';

/// Height of the photo on a session card; it is as wide as the card. The
/// side shown first has it large, unless the answer field and the keyboard
/// leave little room.
abstract final class CardPhotoSize {
  /// A closed card before a way to answer is chosen.
  static const double face = 190;

  /// A closed card with the four options of «Варианты».
  static const double choosing = 160;

  /// A closed card with the answer field above the keyboard.
  static const double typing = 96;

  /// An open card: after a tap on selection, «Показать» or an answer.
  static const double open = 190;

  /// The photo on a closed card answered as [answer] says.
  static double closed(CardAnswer answer) {
    if (answer.isTyping) return typing;

    return answer.isChoosing ? choosing : face;
  }
}
