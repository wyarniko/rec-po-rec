import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/learning/review_forecast.dart';
import 'package:rec_po_rec/features/home/review_outlook.dart';
import 'package:rec_po_rec/features/shell/screen_title.dart';
import 'package:rec_po_rec/features/shell/scrolling_column.dart';
import 'package:rec_po_rec/features/stats/forecast_card.dart';
import 'package:rec_po_rec/features/stats/goal_summary_card.dart';
import 'package:rec_po_rec/features/stats/practice_days.dart';
import 'package:rec_po_rec/features/stats/streak_card.dart';
import 'package:rec_po_rec/features/stats/word_state_counts.dart';
import 'package:rec_po_rec/features/stats/word_states_card.dart';

/// The «Статистика» tab: the streak with the last 14 days, words by state,
/// the review forecast for a week and the daily goal.
class StatsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final now = store.now();
    final forecast = ReviewForecast.fromProgress(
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
              GoalSummaryCard(progress: store.dailyProgress()),
            ],
          ),
        ),
      ],
    );
  }
}
