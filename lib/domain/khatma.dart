import 'dates.dart';

const quranPages = 604;

/// A plan to read all pages in [days]. Missed days are spread over what is
/// left, so there is nothing to catch up on.
class Khatma {
  const Khatma({required this.start, required this.days, required this.next, this.dayStartPage = 1, this.day = ''});
  factory Khatma.fromJson(Map<String, dynamic> j) => Khatma(start: j['start'] as String, days: j['days'] as int, next: j['next'] as int, dayStartPage: j['dayStart'] as int? ?? 1, day: j['day'] as String? ?? '');
  final Day start;
  final int days;

  /// First page not read yet, 605 when finished.
  final int next;

  /// Where reading stood when [day] began.
  final int dayStartPage;
  final Day day;
  Map<String, dynamic> toJson() => {'start': start, 'days': days, 'next': next, 'dayStart': dayStartPage, 'day': day};
  bool get finished => next > quranPages;

  /// Today's pages, inclusive.
  (int, int) portion(Day today) {
    final from = day == today ? dayStartPage : next;
    final left = (days - daysBetween(start, today)).clamp(1, days);
    final size = ((quranPages - from + 1) / left).ceil();
    return (from.clamp(1, quranPages), (from + size - 1).clamp(1, quranPages));
  }

  bool doneToday(Day today) => finished || next > portion(today).$2;

  /// Only the page that is next moves the plan forward.
  Khatma read(int page, Day today) => page != next ? this : Khatma(start: start, days: days, next: next + 1, dayStartPage: day == today ? dayStartPage : next, day: today);
}
