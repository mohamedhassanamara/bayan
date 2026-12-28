import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/lesson.dart';
import '../domain/quran/text.dart';
import '../domain/srs.dart';
import 'published.dart';
import 'quran.dart';

typedef PlanKey = ({AyahRef r, bool ar, int attempt});

/// The lesson of one ayah in one language. A new [attempt] asks other questions.
final lessonPlanProvider = FutureProvider.autoDispose.family<LessonPlan, PlanKey>((ref, k) async {
  final q = ref.watch(quranProvider), r = k.r;
  final words = k.ar ? ref.watch(wordMeaningsProvider(r.surah).future) : ref.watch(glossProvider(r.surah).future);
  final meanings = ref.watch(meaningsProvider((surah: r.surah, ar: k.ar)).future);
  final similar = ref.watch(similarProvider(r.surah).future);
  final List<List<String?>?> w = await words;
  return buildLesson(
    surah: r.surah, ayah: r.ayah, index: q.indexOf(r), text: q.text(r), attempt: k.attempt,
    wordMeanings: w[r.ayah - 1], meanings: [for (final t in await meanings) t?.plain], similar: (await similar)[r.ayah - 1],
    words: (i) => coreWords(q.text(q.refAt(i))),
    last: (i) {
      final x = q.refAt(i);
      return x.ayah == q.surah(x.surah).count;
    },
  );
});
