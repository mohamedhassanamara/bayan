import 'dart:math' as math;

import 'quran/rng.dart';
import 'quran/text.dart';

/// Placement test. Questions are generated from the Quran text and a seed and
/// graded by exact comparison, so a result is always real.
class TestAyah {
  TestAyah(this.n, String source) : words = coreWords(source) {
    text = words.join(' ');
  }
  final int n;

  /// Words without attached pause signs, so a word equals itself wherever a
  /// pause sign happens to follow it.
  final List<String> words;
  late final String text;
}

class TestTile {
  const TestTile(this.id, this.text, {required this.real});
  final int id;
  final String text;
  final bool real;
}

sealed class Question {
  const Question(this.ayah);
  final int ayah;
}

class NextQuestion extends Question {
  const NextQuestion(super.ayah, {required this.askPrevious, required this.options, required this.answer});
  final bool askPrevious;
  final List<int> options;
  final int answer;
  bool check(int picked) => picked == answer;
}

class RebuildQuestion extends Question {
  const RebuildQuestion(super.ayah, {required this.cue, required this.tiles, required this.answer});

  /// Previous ayah, or null for the first ayah of a surah.
  final int? cue;
  final List<TestTile> tiles;
  final List<String> answer;
  bool check(List<int> placed) {
    if (placed.length != answer.length) return false;
    for (var i = 0; i < placed.length; i++) {
      if (tiles.firstWhere((t) => t.id == placed[i]).text != answer[i]) return false;
    }
    return true;
  }
}

class FillQuestion extends Question {
  const FillQuestion(super.ayah, {required this.hidden, required this.bank});
  final List<int> hidden;
  final List<TestTile> bank;

  /// [filled] maps a hidden word index to a bank tile id.
  bool check(List<String> words, Map<int, int> filled) =>
      hidden.every((i) => filled[i] != null && bank.firstWhere((t) => t.id == filled[i]).text == words[i]);
}

class OrderQuestion extends Question {
  const OrderQuestion(super.ayah, {required this.items, required this.answer});
  final List<int> items;
  final List<int> answer;

  /// Compared by text: two ayahs with identical text are interchangeable.
  bool check(List<int> placed, List<TestAyah> ayahs) {
    String text(int n) => ayahs.firstWhere((a) => a.n == n).text;
    if (placed.length != answer.length) return false;
    for (var i = 0; i < placed.length; i++) {
      if (text(placed[i]) != text(answer[i])) return false;
    }
    return true;
  }
}

const maxQuestions = 10;
const maxWordsInteractive = 16;
const orderSize = 4;

int maxMisses(int total) => (total * 0.1).floor();
bool isPass(int correct, int total) => total > 0 && total - correct <= maxMisses(total);

/// All ayahs when 10 or fewer, else 10 evenly spaced ones with both ends.
List<int> sampleScope(int from, int to, {int max = maxQuestions}) {
  final all = [for (var a = from; a <= to; a++) a];
  if (all.length <= max) return all;
  return [for (var i = 0; i < max; i++) all[(i * (all.length - 1) / (max - 1) + 0.5).floor()]];
}

List<Question> buildTest(List<TestAyah> ayahs, List<int> scope, int seed) {
  final r = mulberry32(seed);
  final byN = {for (final a in ayahs) a.n: a};
  final kinds = scope.length >= orderSize ? 4 : 3;
  return [
    for (var i = 0; i < scope.length; i++)
      () {
        final a = byN[scope[i]]!;
        final kind = a.words.length <= maxWordsInteractive ? i % kinds : 0;
        final q = switch (kind) {
          1 => _rebuild(ayahs, a, r),
          2 => _fill(ayahs, a, r),
          3 => _order(ayahs, a.n, r),
          _ => _next(ayahs, a.n, r),
        };
        return q ?? _next(ayahs, a.n, r) ?? _fill(ayahs, a, r) ?? _rebuild(ayahs, a, r) ?? _order(ayahs, a.n, r)!;
      }(),
  ];
}

Question? _next(List<TestAyah> ayahs, int n, double Function() r) {
  final last = ayahs.last.n;
  final prev = n == last;
  final answer = prev ? n - 1 : n + 1;
  final byN = {for (final a in ayahs) a.n: a};
  final right = byN[answer], shown = byN[n];
  if (right == null || shown == null) return null;
  final cands = shuffled([
    for (final a in ayahs)
      if (a.n != n && a.n != answer && a.text != right.text && a.text != shown.text) a,
  ], r);
  int score(TestAyah a) => (a.words.length - right.words.length).abs() - (a.words.first == right.words.first ? 3 : 0);
  final order = List.generate(cands.length, (i) => i)
    ..sort((x, y) {
      final d = score(cands[x]) - score(cands[y]);
      return d != 0 ? d : x - y;
    });
  final picked = <TestAyah>[];
  for (final i in order) {
    if (picked.length == 3) break;
    if (picked.any((p) => p.text == cands[i].text)) continue;
    picked.add(cands[i]);
  }
  if (picked.length < 2) return null;
  return NextQuestion(n, askPrevious: prev, options: shuffled([answer, for (final p in picked) p.n], r), answer: answer);
}

/// Words of the nearest ayahs first, distinct, none of them in [own].
List<String> _distractors(List<TestAyah> ayahs, int n, List<String> own, int count, double Function() r) {
  final have = own.toSet();
  final rings = <int, List<TestAyah>>{};
  for (final a in ayahs) {
    if (a.n != n) (rings[(a.n - n).abs()] ??= []).add(a);
  }
  final out = <String>[];
  for (final d in rings.keys.toList()..sort()) {
    for (final w in shuffled([for (final a in rings[d]!) ...a.words], r)) {
      if (out.length >= count) return out;
      if (!have.contains(w) && !out.contains(w)) out.add(w);
    }
  }
  return out;
}

Question? _rebuild(List<TestAyah> ayahs, TestAyah a, double Function() r) {
  final extra = _distractors(ayahs, a.n, a.words, a.words.length, r);
  if (extra.length < a.words.length) return null;
  final tiles = shuffled([
    for (var i = 0; i < a.words.length; i++) TestTile(i, a.words[i], real: true),
    for (var i = 0; i < extra.length; i++) TestTile(1000 + i, extra[i], real: false),
  ], r);
  return RebuildQuestion(a.n, cue: a.n > 1 ? a.n - 1 : null, tiles: tiles, answer: a.words);
}

Question? _fill(List<TestAyah> ayahs, TestAyah a, double Function() r) {
  final frac = 0.5 + r() * 0.25;
  final count = math.min(a.words.length, math.max(1, (a.words.length * frac + 0.5).floor()));
  final hidden = shuffled(List.generate(a.words.length, (i) => i), r).take(count).toList()..sort();
  final extra = _distractors(ayahs, a.n, a.words, count, r);
  if (extra.length < count) return null;
  final bank = shuffled([
    for (final i in hidden) TestTile(i, a.words[i], real: true),
    for (var i = 0; i < extra.length; i++) TestTile(1000 + i, extra[i], real: false),
  ], r);
  return FillQuestion(a.n, hidden: hidden, bank: bank);
}

Question? _order(List<TestAyah> ayahs, int n, double Function() r) {
  final last = ayahs.last.n;
  if (last < orderSize) return null;
  final start = math.min(n, last - orderSize + 1);
  final nums = [for (var i = 0; i < orderSize; i++) start + i];
  final items = [for (final x in nums) ayahs.firstWhere((a) => a.n == x)];
  if (items.any((a) => a.words.length > maxWordsInteractive)) return null;
  if ({for (final a in items) a.text}.length < 2) return null;
  bool same(List<int> x) => [for (var i = 0; i < x.length; i++) x[i] == nums[i]].every((b) => b);
  var out = shuffled(nums, r);
  for (var k = 0; k < 8 && same(out); k++) {
    out = shuffled(nums, r);
  }
  if (same(out)) out = [...nums.skip(1), nums.first];
  return OrderQuestion(n, items: out, answer: nums);
}
