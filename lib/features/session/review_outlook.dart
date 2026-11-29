import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/domain/learning/review_forecast.dart';

/// Reviews waiting by the end of tomorrow: the forecast on «Цель
/// выполнена» and in the overload warning. Words memorized today are due
/// today and come back tomorrow, so both days count.
int reviewsByTomorrow(AppStore store) => ReviewForecast.fromProgress(
  store.progress.values,
  now: store.now(),
  days: 2,
).dueByEndOfTomorrow;
