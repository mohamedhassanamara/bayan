import 'package:bayan/data/progress.dart';
import 'package:bayan/domain/dates.dart';
import 'package:bayan/domain/srs.dart';

const tunis = {'lat': 36.8065, 'lon': 10.1815, 'place': 'Tunis', 'placeAr': 'تونس', 'zone': 'Africa/Tunis', 'method': 'tunisia'};

/// A learner a few weeks in.
Progress sampleProgress(Day today, {bool due = true}) {
  final ayahs = <AyahRef, AyahProgress>{};
  void learn(int s, int from, int to, int stage, int dueIn, {bool weak = false}) {
    for (var a = from; a <= to; a++) {
      ayahs[(surah: s, ayah: a)] = AyahProgress(learnedOn: addDays(today, -20), schedule: Schedule(stage: stage, due: addDays(today, dueIn), weak: weak), journal: a == 1 ? 'Read this slowly at Fajr.' : '');
    }
  }

  learn(1, 1, 7, 4, 12);
  learn(114, 1, 6, 4, 9);
  learn(113, 1, 5, 2, due ? 0 : 5);
  learn(112, 1, 2, 0, 1);
  return Progress(
    ayahs: ayahs, nurBase: 420,
    understood: {for (final (s, a) in [(1, 1), (1, 2), (1, 5), (114, 1), (112, 1), (112, 3), (112, 4), (36, 1), (36, 2)]) (surah: s, ayah: a): today},
    days: {for (final d in [0, 1, 2, 4, 5, 6, 7]) addDays(today, -d): DayActivity(lessons: d == 0 ? 0 : 1, reviews: d == 0 ? 1 : 2, nur: 40)},
    kv: const {'lastRead': {'s': 18, 'a': 10}},
  );
}
