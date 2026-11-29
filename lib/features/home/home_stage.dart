/// Which of its three faces the «Учить» tab shows.
enum HomeStage {
  /// Nothing studied yet: how learning works and «Отобрать первые 5 слов».
  firstDay,

  /// Something to do: the plan for today and «Начать занятие».
  today,

  /// Nothing left for now: «На сегодня всё» and when the next words come.
  done,
}
