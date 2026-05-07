import 'dart:convert';
import 'package:http/http.dart' as http;

Map<DateTime, List<String>> getOntarioHolidays(int year) {
  return {
    DateTime(year, 1, 1): ["New Year's Day"],
    _nthWeekdayOfMonth(year, 2, DateTime.monday, 3): ["Family Day"],
    _nthWeekdayOfMonth(year, 4, DateTime.friday, 1): ["Good Friday"],
        _nthWeekdayOfMonth(year, 4, DateTime.monday, 1): ["Easter Monday"],
    _lastMondayBefore(year, 5, 25): ["Victoria Day"],
    DateTime(year, 7, 1): ["Canada Day"],
    _nthWeekdayOfMonth(year, 8, DateTime.monday, 1): ["Civic Holiday"],
    _nthWeekdayOfMonth(year, 9, DateTime.monday, 1): ["Labour Day"],
    _nthWeekdayOfMonth(year, 10, DateTime.monday, 2): ["Thanksgiving"],
    DateTime(year, 12, 25): ["Christmas Day"],
  };
}

DateTime _nthWeekdayOfMonth(int year, int month, int weekday, int n) {
  DateTime firstDay = DateTime(year, month, 1);
  int offset = (weekday - firstDay.weekday + 7) % 7;
  return firstDay.add(Duration(days: offset + (n - 1) * 7));
}

DateTime _lastMondayBefore(int year, int month, int day) {
  DateTime date = DateTime(year, month, day);

  while (date.weekday != DateTime.monday) {
    date = date.subtract(const Duration(days: 1));
  }

  return date;
}