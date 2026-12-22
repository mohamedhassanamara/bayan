/// Renders the small interface sounds from the prototype's synth settings.
/// `dart run tool/render_sounds.dart` writes assets/sounds/*.wav.
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

const rate = 32000;
double hz(String n) {
  const semis = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11};
  final sharp = n.contains('#') ? 1 : 0;
  final midi = 12 * (int.parse(n[n.length - 1]) + 1) + semis[n[0]]! + sharp;
  return 440 * math.pow(2, (midi - 69) / 12).toDouble();
}

double db(double x) => math.pow(10, x / 20).toDouble();

/// Attack is linear; decay and release fall exponentially, as in Tone.js.
double env(double t, double dur, double a, double d, double s, double r) {
  double held(double t) => t < a ? t / a : (t < a + d ? s + (1 - s) * math.exp(-(t - a) / (d / 5)) : s);
  if (t < dur) return held(t);
  return held(dur) * math.exp(-(t - dur) / (r / 5));
}

typedef Note = (String, double, double);
List<double> poly(List<Note> notes) {
  final end = notes.map((n) => n.$2 + n.$3 + .8).reduce(math.max);
  final out = List.filled((end * rate).ceil(), 0.0);
  for (final (n, dur, at) in [for (final x in notes) (x.$1, x.$2, x.$3)]) {
    final f = hz(n), g = db(-8), from = (at * rate).round();
    for (var i = from; i < out.length; i++) {
      final t = (i - from) / rate;
      if (t > dur + .8) break;
      out[i] += math.sin(2 * math.pi * f * t) * env(t, dur, .04, .3, .1, .8) * g;
    }
  }
  return out;
}

List<double> membrane(String n, double dur, {double gain = -12}) {
  final f = hz(n), out = List.filled(((dur + .2) * rate).ceil(), 0.0);
  var ph = 0.0;
  for (var i = 0; i < out.length; i++) {
    final t = i / rate;
    final ff = t < .05 ? f * 2 * math.pow(.5, t / .05) : f; // Tone starts at note x octaves (2)
    ph += 2 * math.pi * ff / rate;
    out[i] = math.sin(ph) * env(t, dur, .001, .2, .01, .2) * db(gain);
  }
  return out;
}

void write(String name, List<double> s) {
  final peak = s.fold(0.0, (a, b) => math.max(a, b.abs()));
  final k = peak > .89 ? .89 / peak : 1.0;
  final fade = (.01 * rate).round();
  final d = ByteData(44 + s.length * 2);
  void str(int o, String v) => [for (var i = 0; i < 4; i++) d.setUint8(o + i, v.codeUnitAt(i))];
  str(0, 'RIFF');
  d.setUint32(4, 36 + s.length * 2, Endian.little);
  str(8, 'WAVE');
  str(12, 'fmt ');
  d
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, rate, Endian.little)
    ..setUint32(28, rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  str(36, 'data');
  d.setUint32(40, s.length * 2, Endian.little);
  for (var i = 0; i < s.length; i++) {
    final tail = s.length - i < fade ? (s.length - i) / fade : 1.0;
    d.setInt16(44 + i * 2, (s[i] * k * tail * 32767).round().clamp(-32768, 32767), Endian.little);
  }
  File('assets/sounds/$name.wav').writeAsBytesSync(d.buffer.asUint8List());
  stdout.writeln('$name ${(s.length / rate).toStringAsFixed(2)}s peak ${(peak * k).toStringAsFixed(2)}');
}

void main() {
  Directory('assets/sounds').createSync(recursive: true);
  const n16 = .125, n8 = .25, n4 = .5, n2 = 1.0;
  write('tap', membrane('C3', n16));
  write('wrong', membrane('G2', n8));
  write('correct', poly([('E5', n8, 0), ('G#5', n8, .1), ('B5', n4, .2)]));
  write('stage', poly([('C5', n8, 0), ('G5', n4, .12)]));
  write('complete', poly([('C5', n8, 0), ('E5', n8, .15), ('G5', n8, .3), ('C6', n2, .45)]));
  write('bloom', poly([('E5', n16, 0), ('G#5', n16, .08), ('B5', n16, .16), ('E6', n4, .24)]));
  write('streak', poly([('C5', n16, 0), ('G5', n16, .1), ('C6', n4, .2)]));
}
