/// Word timing for follow-along: flat `[from0, to0, from1, to1, ...]` in ms.
class WordTimings {
  const WordTimings(this.flat);
  final List<int> flat;
  int get wordCount => flat.length ~/ 2;

  /// Last word that has started; -1 during the lead-in; stays on the last word.
  int wordAt(int ms) {
    var lo = 0, hi = wordCount - 1, ans = -1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      if (flat[mid * 2] <= ms) {
        ans = mid;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return ans;
  }

  int _clamp(int w) => w < 0 ? 0 : (w >= wordCount ? wordCount - 1 : w);
  Duration start(int word) => Duration(milliseconds: flat[_clamp(word) * 2]);
  Duration end(int word) => Duration(milliseconds: flat[_clamp(word) * 2 + 1]);
}

/// Validates raw `[index, position, from, to]` rows; null when they cannot be
/// mapped safely to [wordCount] words.
List<int>? normalizeSegments(List<List<num>> raw, int wordCount) {
  if (wordCount <= 0 || raw.length != wordCount) return null;
  final out = <int>[];
  num prevEnd = 0;
  for (var i = 0; i < raw.length; i++) {
    final [_, pos, from, to] = raw[i];
    if (pos != i + 1 || from < prevEnd || to < from) return null;
    out
      ..add(from.toInt())
      ..add(to.toInt());
    prevEnd = to;
  }
  return out;
}

/// Pause between repeats: played length at the current speed times a factor.
Duration repeatGap(Duration clip, double speed, double factor) =>
    Duration(milliseconds: (clip.inMilliseconds / (speed == 0 ? 1 : speed) * factor).round());

bool hasNextRepeat(int index, int total) => total == 0 || index < total;
