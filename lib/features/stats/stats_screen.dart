import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/features/home/review_outlook.dart';
import 'package:rec_po_rec/features/shell/screen_title.dart';
import 'package:rec_po_rec/features/shell/scrolling_column.dart';
import 'package:rec_po_rec/features/stats/forecast_card.dart';
import 'package:rec_po_rec/features/stats/forms_card.dart';
import 'package:rec_po_rec/features/stats/practice_days.dart';
import 'package:rec_po_rec/features/stats/streak_card.dart';
import 'package:rec_po_rec/features/stats/word_forecast.dart';
import 'package:rec_po_rec/features/stats/word_state_counts.dart';
import 'package:rec_po_rec/features/stats/word_states_card.dart';

/// The «Статистика» tab: the streak with the last two weeks, words by
/// state and the words coming to review in the next week. Everything is
/// counted in words; form cards (ADR 0004) have a card of their own while
/// the form drills are on and some forms are in review.
class StatsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final now = store.now();
    final forecast = wordForecast(
      ReviewOutlook.scheduledCards(store),
      now: now,
    );

    return Column(
      children: [
        const ScreenTitle('Статистика'),
        Expanded(
          child: ScrollingColumn(
            spacing: 12,
            children: [
              StreakCard(
                streak: store.streak(),
                practiceDays: practiceDays(store.log),
                now: now,
              ),
              WordStatesCard(counts: WordStateCounts.fromStore(store)),
              ForecastCard(forecast: forecast, now: now),
              ?_formsCard(store),
            ],
          ),
        ),
      ],
    );
  }

  /// The forms in review and due today, once there are any.
  static FormsCard? _formsCard(AppStore store) {
    if (!store.settings.formDrills) return null;
    final forms = store.formCounts();
    if (forms.reviewing == 0) return null;

    return FormsCard(reviewing: forms.reviewing, dueToday: forms.dueToday);
  }
}
