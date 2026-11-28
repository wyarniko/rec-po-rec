import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';

import 'card_swipe_perf_app.dart';

/// Frame timing of the card swipe: the speed budget of ADR 0001, decision 2.
///
/// Runs only through `make perf`, in profile mode on a physical phone. The
/// frame summary lands in `build/integration_response_data.json` under
/// [_reportKey].
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('card follows the finger without dropped frames', (tester) async {
    await tester.pumpWidget(const CardSwipePerfApp());
    await tester.pumpAndSettle();
    final card = find.byType(SwipeCard);
    final width = tester.getSize(card).width;

    await binding.watchPerformance(() async {
      for (var round = 0; round < _rounds; round++) {
        // Short drag: the card springs back.
        await _drag(tester, card, width * -0.2);
        // Long drag: the card flies away and the next word comes.
        await _drag(tester, card, width * (round.isEven ? -0.6 : 0.6));
      }
    }, reportKey: _reportKey);
  });
}

const _reportKey = 'card_swipe';

const _rounds = 15;

/// Pointer events per second: enough for a 120 Hz screen.
const double _pointerFrequency = 120;

Future<void> _drag(WidgetTester tester, Finder card, double distance) async {
  await tester.timedDrag(
    card,
    Offset(distance, 0),
    const Duration(milliseconds: 500),
    frequency: _pointerFrequency,
  );
  await tester.pumpAndSettle();
}
