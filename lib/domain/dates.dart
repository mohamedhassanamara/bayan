/// Calendar days are plain `YYYY-MM-DD` strings in the learner's local time
/// zone. Arithmetic runs on UTC dates, so daylight saving never adds or loses
/// a day.
typedef Day = String;

String _p2(int n) => n.toString().padLeft(2, '0');

Day toDay(DateTime local) => '${local.year.toString().padLeft(4, '0')}-${_p2(local.month)}-${_p2(local.day)}';

DateTime _utc(Day d) => DateTime.utc(int.parse(d.substring(0, 4)), int.parse(d.substring(5, 7)), int.parse(d.substring(8, 10)));

Day addDays(Day day, int n) => toDay(_utc(day).add(Duration(days: n)));

/// Whole days from [a] to [b].
int daysBetween(Day a, Day b) => _utc(b).difference(_utc(a)).inDays;

bool isDay(Object? v) => v is String && RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(v);

/// Midnight of [day] in local time (for formatting only).
DateTime dayToLocal(Day day) => DateTime(int.parse(day.substring(0, 4)), int.parse(day.substring(5, 7)), int.parse(day.substring(8, 10)));

/// 1 = Monday ... 7 = Sunday.
int weekdayOf(Day day) => _utc(day).weekday;
