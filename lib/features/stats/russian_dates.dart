/// Russian names of days and months for the statistics.
library;

/// Short names of the weekdays, Monday first.
const weekdayNames = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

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
String weekdayShort(DateTime date) => weekdayNames[date.weekday - 1];

/// «28 ноября».
String dayAndMonth(DateTime date) => '${date.day} ${_months[date.month - 1]}';
