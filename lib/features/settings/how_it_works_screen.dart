import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/features/dictionary/screen_back_button.dart';
import 'package:rec_po_rec/features/settings/grade_meanings.dart';
import 'package:rec_po_rec/features/shell/numbered_step.dart';
import 'package:rec_po_rec/features/shell/panel.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

/// Opens «Как это работает».
Future<void> openHowItWorks(BuildContext context) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (context) => const HowItWorksScreen()));

/// «Как это работает»: the way of a word from selection to mastered, the
/// gestures and the buttons that repeat them, undo, the daily goal and the
/// streak, in plain words (`docs/product/learning.md`). Numbers that the
/// settings change are read from them.
class HowItWorksScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const ScreenBackButton(),
        title: const Text('Как это работает'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: const [
          _Intro(),
          _Section(title: 'Путь слова', child: _WordWay()),
          _FalseFriendNote(),
          _Section(title: 'Жесты и кнопки', child: _Gestures()),
          _Section(title: 'Цель дня и серия', child: _GoalAndStreak()),
          _Section(title: 'Занятие', child: _Session()),
          _Section(title: 'Тренировка форм', child: _FormDrills()),
        ],
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: Panel.borderRadius,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Text(
          'Каждое слово проходит три шага: отбор, заучивание и повторение — '
          'пока не будет освоено. Слова, которые вы уже знаете, отсеиваются '
          'на первом же шаге.',
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: scheme.onPrimaryContainer),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const new({required this.title, required this.child});

  final String title;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          Panel(child: child),
        ],
      ),
    );
  }
}

/// Selection, learning, review and mastered as numbered steps.
class _WordWay extends StatelessWidget {
  const new();

  static const _learning =
      'Карточка показывает одну сторону слова, другую нужно вспомнить. '
      'Откройте ответ и оцените себя: «Запомнил» — слово уходит на '
      'повторение, «Показать ещё» — вернётся через несколько карточек. '
      'В меню «⋮» карточки можно выбрать другой способ: писать ответ или '
      'выбирать из четырёх.';

  static const _review =
      'Запомненное слово возвращается через 30 минут, 3 часа, день, 5 дней, '
      'а дальше паузы растут. «Вспомнил» — следующая пауза длиннее. «Не '
      'вспомнил» — слово вернётся в этом же занятии, а пауза станет короче.';

  @override
  Widget build(BuildContext context) {
    final settings = AppStoreScope.of(context).settings;
    final mastery = settings.masteryThresholdDays;
    final steps = [
      ('Отбор', _selection(settings.dailyGoal)),
      ('Заучивание', _learning),
      ('Повторение', _review),
      ('Освоено', _mastered(mastery)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 18,
      children: [
        for (final (index, (title, text)) in steps.indexed)
          NumberedStep(number: index + 1, title: title, text: text),
      ],
    );
  }

  static String _selection(int goal) =>
      'Новые слова из выбранных категорий приходят по одному. Знакомое '
      'отметьте «Уже знаю» — оно больше не придёт. Незнакомое — «Начать '
      'учить». Когда набраны все слова цели дня (${wordsText(goal)}), '
      'начинается заучивание.';

  static String _mastered(int days) =>
      'Когда пауза дошла до ${daysText(days)}, слово освоено и больше не '
      'приходит. Срок меняется в настройке «Когда слово освоено».';
}

/// A false friend cannot be dismissed unseen; ponos is the example of the
/// documentation.
class _FalseFriendNote extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
      child: Text.rich(
        TextSpan(
          children: [
            const TextSpan(
              text:
                  'Ложный друг похож на русское слово, но значит другое. '
                  'Его нельзя отметить «Уже знаю», не открыв перевод: '
                  'например, ',
            ),
            TextSpan(
              text: 'ponos',
              style: TextStyle(
                fontFamily: AppTheme.serbianFontFamily,
                fontWeight: FontWeight.w600,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const TextSpan(text: ' — «гордость».'),
          ],
        ),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Which side means «знаю», the buttons, grading after the answer, undo.
class _Gestures extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final inverted = AppStoreScope.of(context).settings.invertSwipes;
    final know = inverted ? 'вправо' : 'влево';
    final dontKnow = inverted ? 'влево' : 'вправо';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        _Paragraph(
          'Смахните карточку $know — «знаю», $dontKnow — «не знаю». '
          'Сторону «Знаю» можно поменять в настройках, раздел «Занятие».',
        ),
        const _Paragraph(
          'Под открытой карточкой две кнопки с теми же действиями и на тех же '
          'сторонах: нажать кнопку или смахнуть карточку — одно и то же.',
        ),
        GradeMeanings(inverted: inverted),
        const _Paragraph(
          'В заучивании и повторении сначала ответьте, потом оцените: '
          'смахнутая закрытая карточка просто откроется.',
        ),
        const _Paragraph(
          'Ошиблись с оценкой — нажмите стрелку вверху: карточка вернётся '
          'такой, какой была.',
        ),
      ],
    );
  }
}

class _GoalAndStreak extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final goal = AppStoreScope.of(context).settings.dailyGoal;
    final words = countText(goal, 'новое слово', 'новых слова', 'новых слов');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        _Paragraph(
          'Цель дня — сколько новых слов вы хотите запомнить за день, сейчас '
          '$words. Засчитывается слово, которое вы запомнили и отправили на '
          'повторение. Это ориентир, а не лимит: учить больше можно, но '
          'каждое новое слово потом вернётся на повторение.',
        ),
        const _Paragraph(
          'Серия — сколько дней подряд вы занимаетесь. День засчитан, если '
          'вы ответили хотя бы на одну карточку в заучивании или повторении; '
          'отбор и «Пролистать» не считаются. Новый день начинается в '
          'полночь.',
        ),
      ],
    );
  }
}

class _Session extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        _Paragraph(
          '«Начать занятие» на главной даёт сначала слова на повторение, '
          'потом новые. Под этой кнопкой можно взять только повторение или '
          'только новые слова.',
        ),
        _Paragraph(
          '«Пролистать карточки» — просмотр без оценки: на прогресс и '
          'статистику он не влияет.',
        ),
      ],
    );
  }
}

/// When the forms of a word open and what a gap is (ADR 0004).
class _FormDrills extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final settings = AppStoreScope.of(context).settings;
    final limit = countText(
      settings.newFormsPerDay,
      'новая форма',
      'новые формы',
      'новых форм',
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        const _Paragraph(
          'Когда слово держится в памяти — пауза между его повторениями '
          'дошла до 5 дней, — открываются его формы: падежи, лица, времена. '
          'Каждая форма — отдельная карточка: предложение, где форма '
          'заменена пропуском, перевод предложения и само слово подсказкой. '
          'Впишите или выберите форму — после ответа карточка покажет, что '
          'это за форма.',
        ),
        _Paragraph(
          'Формы заучиваются и повторяются по тем же интервалам, что слова, '
          'но в цель дня и статистику слов не входят; ответы засчитываются '
          'в серию. В день приходит не больше, чем $limit. '
          '${settings.formDrills ? 'Тренировка включена' : 'Тренировку можно включить'} '
          'в настройках, «Занятие».',
        ),
      ],
    );
  }
}

class _Paragraph extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: Theme.of(context).textTheme.bodyMedium);
  }
}
