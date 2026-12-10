import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/rec_po_rec_app.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/home/categories_row.dart';
import 'package:rec_po_rec/features/home/done_card.dart';
import 'package:rec_po_rec/features/home/first_day_card.dart';
import 'package:rec_po_rec/features/home/forms_row.dart';
import 'package:rec_po_rec/features/home/home_plan.dart';
import 'package:rec_po_rec/features/home/home_row.dart';
import 'package:rec_po_rec/features/home/home_row_group.dart';
import 'package:rec_po_rec/features/home/home_stage.dart';
import 'package:rec_po_rec/features/home/next_review_row.dart';
import 'package:rec_po_rec/features/home/streak_row.dart';
import 'package:rec_po_rec/features/home/today_card.dart';
import 'package:rec_po_rec/features/reference/how_to_read_screen.dart';
import 'package:rec_po_rec/features/reference/serbian_letter.dart';
import 'package:rec_po_rec/features/settings/how_it_works_screen.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';
import 'package:rec_po_rec/features/shell/screen_title.dart';
import 'package:rec_po_rec/features/shell/scrolling_column.dart';

/// The «Учить» tab in one of three faces ([HomeStage]): the first day
/// explains how learning works, an ordinary day shows the plan and
/// «Начать занятие», and «На сегодня всё» says when the next words come.
class HomeScreen extends StatelessWidget {
  const new({this.onChangeCategories, super.key});

  /// Opens the «Словарь» tab, where categories are chosen.
  final VoidCallback? onChangeCategories;

  @override
  Widget build(BuildContext context) {
    final plan = HomePlan.fromStore(AppStoreScope.of(context));
    final stage = plan.stage;

    return Column(
      children: [
        _Header(howToRead: stage != HomeStage.firstDay),
        Expanded(
          child: ScrollingColumn(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            spacing: 14,
            children: switch (stage) {
              HomeStage.firstDay => _firstDay(plan),
              HomeStage.today => _today(context, plan),
              HomeStage.done => _done(context, plan),
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _firstDay(HomePlan plan) => [
    FirstDayCard(plan: plan, onChooseCategories: onChangeCategories),
    HomeRowGroup([
      CategoriesRow(
        newWords: plan.newWords,
        onTap: onChangeCategories,
        countAll: true,
      ),
      const _HowToReadRow(),
      const _HowItWorksRow(),
    ]),
  ];

  List<Widget> _today(BuildContext context, HomePlan plan) {
    final store = AppStoreScope.of(context);
    final nextAt = plan.review.nextAt;

    return [
      TodayCard(plan: plan),
      HomeRowGroup([
        StreakRow(streak: store.streak()),
        if (nextAt != null)
          NextReviewRow(review: plan.review, nextAt: nextAt, now: store.now()),
        ?_formsRow(store),
      ]),
      _links(plan),
    ];
  }

  List<Widget> _done(BuildContext context, HomePlan plan) {
    final store = AppStoreScope.of(context);

    return [
      DoneCard(plan: plan, onChooseCategories: onChangeCategories),
      HomeRowGroup([StreakRow(streak: store.streak()), ?_formsRow(store)]),
      _links(plan),
    ];
  }

  /// The form counter, while the form drills are on.
  static Widget? _formsRow(AppStore store) {
    if (!store.settings.formDrills) return null;
    final counts = store.formCounts();

    return FormsRow(reviewing: counts.reviewing, dueToday: counts.dueToday);
  }

  Widget _links(HomePlan plan) => HomeRowGroup([
    CategoriesRow(newWords: plan.newWords, onTap: onChangeCategories),
    const _BrowseRow(),
  ]);
}

/// «Reč po reč» and, after the first day, «Как читать».
class _Header extends StatelessWidget {
  const new({required this.howToRead});

  final bool howToRead;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ScreenTitle.height,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 20, end: 8),
        child: Row(
          children: [
            const Expanded(child: _Brand()),
            if (howToRead)
              TextButton.icon(
                onPressed: () => unawaited(openHowToRead(context)),
                icon: const Icon(Icons.text_fields),
                label: const Text('Как читать'),
              ),
          ],
        ),
      ),
    );
  }
}

/// «Reč po reč» in the serif of Serbian words.
class _Brand extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        RecPoRecApp.title,
        style: TextStyle(
          fontFamily: AppTheme.serbianFontFamily,
          fontSize: 26,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _HowToReadRow extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    const unknown = SerbianLetter.notInRussian;
    final total = unknown.length + SerbianLetter.asInRussian.length;

    return HomeRow(
      icon: Icons.text_fields,
      title: 'Как читать по-сербски',
      subtitle:
          '${countText(total, 'буква', 'буквы', 'букв')}, '
          '${unknown.length} из них нет в русском',
      onTap: () => unawaited(openHowToRead(context)),
    );
  }
}

class _HowItWorksRow extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return HomeRow(
      icon: Icons.help_outline,
      title: 'Подробнее о занятиях',
      subtitle: 'Жесты и кнопки, цель дня, серия',
      onTap: () => unawaited(openHowItWorks(context)),
    );
  }
}

class _BrowseRow extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return HomeRow(
      icon: Icons.style_outlined,
      title: 'Пролистать карточки',
      subtitle: 'Просмотр без оценки',
      onTap: () => unawaited(openBrowseSetup(context)),
    );
  }
}
