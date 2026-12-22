const _m = 0xFFFFFFFF;

/// 32-bit wrapping multiply (JavaScript `Math.imul`, unsigned view).
int imul(int a, int b) => ((a & _m) * (b & _m)) & _m;

/// mulberry32: the generator of the original web app, so masks, tiles and
/// tests stay identical for the same seed.
double Function() mulberry32(int seed) {
  var t = seed & _m;
  return () {
    t = (t + 0x6d2b79f5) & _m;
    var x = t;
    x = imul(x ^ (x >>> 15), x | 1);
    x = (x ^ (x + imul(x ^ (x >>> 7), x | 61))) & _m;
    return ((x ^ (x >>> 14)) & _m) / 4294967296;
  };
}

/// Fisher-Yates over a copy.
List<T> shuffled<T>(List<T> items, double Function() r) {
  final a = List<T>.of(items);
  for (var i = a.length - 1; i > 0; i--) {
    final j = (r() * (i + 1)).floor();
    final tmp = a[i];
    a[i] = a[j];
    a[j] = tmp;
  }
  return a;
}
