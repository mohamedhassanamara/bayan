import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/course.dart';
import '../domain/srs.dart';
import 'progress.dart';
import 'quran.dart';

/// Learned ayahs per surah, index surah - 1.
final learnedCountsProvider = Provider<List<int>>((ref) {
  final out = List.filled(114, 0);
  for (final k in ref.watch(progressProvider.select((p) => p.ayahs)).keys) {
    out[k.surah - 1]++;
  }
  return out;
});

final masteredCountsProvider = Provider<List<int>>((ref) {
  final out = List.filled(114, 0);
  for (final e in ref.watch(progressProvider.select((p) => p.ayahs)).entries) {
    if (e.value.schedule.isMastered) out[e.key.surah - 1]++;
  }
  return out;
});

SurahStatus statusOf(WidgetRef ref, int s) {
  final l = ref.watch(learnedCountsProvider);
  return surahStatus(s, ref.watch(quranProvider).counts, (x) => l[x - 1]);
}

enum NextKind { review, resume, lesson, allDone }

/// The one next step: reviews first, then an unfinished lesson, then the next ayah.
final nextStepProvider = Provider<({NextKind kind, AyahRef? ref, int due})>((ref) {
  final p = ref.watch(progressProvider);
  final q = ref.watch(quranProvider);
  final due = ref.watch(dueProvider);
  AyahRef? draft;
  for (final d in p.drafts.keys) {
    draft = d;
  }
  final lesson = draft ?? firstUnfinished(q.counts, p.isLearned);
  if (due.isNotEmpty) return (kind: NextKind.review, ref: lesson, due: due.length);
  if (draft != null) return (kind: NextKind.resume, ref: draft, due: 0);
  if (lesson != null) return (kind: NextKind.lesson, ref: lesson, due: 0);
  return (kind: NextKind.allDone, ref: null, due: 0);
});
