import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_button.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/speak_button.dart';

/// Speech with a voice that counts how often it was stopped.
class _Speech extends SilentSpeechService {
  int stops = 0;

  @override
  bool get isAvailable => true;

  @override
  Future<void> stop() {
    stops += 1;

    return Future.value();
  }
}

void main() {
  late _Speech speech;
  late List<String> spoken;

  setUp(() {
    speech = _Speech();
    spoken = [];
  });

  tearDown(() => speech.dispose());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    SpeechScope(
      speech: speech,
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Column(
            children: [
              SpeechButton(text: 'voda', onPressed: () => spoken.add('voda')),
              SpeechButton(
                text: 'ruka',
                tooltip: 'Озвучить ruka',
                onPressed: () => spoken.add('ruka'),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  testWidgets('speaks on tap', (tester) async {
    await pump(tester);

    await tester.tap(find.byTooltip('Озвучить'));

    expect(spoken, ['voda']);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('shows a spinner only for its own text being prepared', (
    tester,
  ) async {
    await pump(tester);

    speech.status.value = const SpeechStatus(preparing: 'voda');
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byTooltip(SpeakButton.preparingLabel), findsOneWidget);
    expect(find.byTooltip('Озвучить ruka'), findsOneWidget);
  });

  testWidgets('a tap while preparing cancels instead of speaking', (
    tester,
  ) async {
    await pump(tester);
    speech.status.value = const SpeechStatus(preparing: 'voda');
    await tester.pump();

    await tester.tap(find.byTooltip(SpeakButton.preparingLabel));

    expect(speech.stops, 1);
    expect(spoken, isEmpty);
  });

  testWidgets('shows the icon again once the sound plays', (tester) async {
    await pump(tester);
    speech.status.value = const SpeechStatus(preparing: 'voda');
    await tester.pump();

    speech.status.value = const SpeechStatus(sounding: 'voda');
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byTooltip('Озвучить'), findsOneWidget);
  });

  testWidgets('is hidden without a callback', (tester) async {
    await tester.pumpWidget(
      SpeechScope(
        speech: speech,
        child: const MaterialApp(
          home: SpeechButton(text: 'voda', onPressed: null),
        ),
      ),
    );

    expect(find.byType(IconButton), findsNothing);
  });
}
