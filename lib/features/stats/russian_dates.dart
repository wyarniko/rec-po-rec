/// Russian names of days and months for the statistics.
library;

const _weekdays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

const _months = [
  'января',
  'февраля',
  'марта',
  'апреля',
  'мая',
  'июня',
  'июля',
  'августа',
  'сентября',
  'октября',
  'ноября',
  'декабря',
];

/// «Пн» … «Вс».
String weekdayShort(DateTime date) => _weekdays[date.weekday - 1];

/// «28 ноября».
String dayAndMonth(DateTime date) => '${date.day} ${_months[date.month - 1]}';
