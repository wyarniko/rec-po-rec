import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/rec_po_rec_app.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/learning/session_config.dart';
import 'package:rec_po_rec/features/home/browse_entry.dart';
import 'package:rec_po_rec/features/home/daily_goal_card.dart';
import 'package:rec_po_rec/features/home/home_tiles.dart';
import 'package:rec_po_rec/features/home/review_outlook.dart';
import 'package:rec_po_rec/features/home/selected_categories.dart';
import 'package:rec_po_rec/features/home/start_buttons.dart';
import 'package:rec_po_rec/features/reference/how_to_read_screen.dart';
import 'package:rec_po_rec/features/shell/scrolling_column.dart';

/// The «Учить» tab: the daily goal, the streak, review waiting, buttons
/// that start a session, the selected categories and «Пролистать».
class HomeScreen extends StatelessWidget {
  const new({this.onChangeCategories, super.key});

  /// «Изменить» next to the selected categories: opens the «Словарь» tab.
  final VoidCallback? onChangeCategories;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final review = ReviewOutlook.fromStore(store);
    final newWords = store.newCandidates().length;
    final portion = min(newWords, const SessionConfig().portionSize);

    return Column(
      children: [
        const _Header(),
        Expanded(
          child: ScrollingColumn(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            children: [
              DailyGoalCard(progress: store.dailyProgress()),
              HomeTiles(
                streak: store.streak(),
                review: review,
                now: store.now(),
              ),
              StartButtons(dueWords: review.dueWords, newWords: portion),
              SelectedCategories(
                newWords: newWords,
                onChange: onChangeCategories,
              ),
              const BrowseEntry(),
            ],
          ),
        ),
      ],
    );
  }
}

/// «Reč po reč» and the «Как читать» button.
class _Header extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 20, end: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                RecPoRecApp.title,
                style: TextStyle(
                  fontFamily: AppTheme.serbianFontFamily,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            IconButton(
              onPressed: () => unawaited(openHowToRead(context)),
              icon: const Icon(Icons.text_fields),
              tooltip: 'Как читать: буквы и звуки',
            ),
          ],
        ),
      ),
    );
  }
}
