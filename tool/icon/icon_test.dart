// Draws the app icon in every size. Run: flutter test tool/icon/icon_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

const _forest = Color(0xFF193326), _hill = Color(0xFF214433), _leaf = Color(0xFF6FAE88), _leafDark = Color(0xFF4B8D69), _twig = Color(0xFFB99A6B);

/// An olive on its branch. [art] scales the drawing inside the square.
void _draw(Canvas c, double s, {bool ground = true, double art = 1, bool mono = false}) {
  if (ground) {
    c.drawRect(Rect.fromLTWH(0, 0, s, s), Paint()..color = _forest);
    c.drawCircle(Offset(s * .5, s * .56), s * .37, Paint()..color = _hill);
  }
  c
    ..save()
    ..translate(s / 2, s / 2)
    ..scale(s / 100 * art)
    ..translate(-50, -50);
  Paint fill(Color x) => Paint()..color = mono ? const Color(0xFFFFFFFF) : x;
  void leaf(Offset at, double angle, double len, double w, Color a, Color b) {
    c
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(angle * pi / 180);
    Path half(double k) => Path()
      ..moveTo(0, 0)
      ..cubicTo(len * .25, -w * k, len * .7, -w * k, len, 0)
      ..close();
    c
      ..drawPath(half(1), fill(a))
      ..drawPath(half(-1), fill(b))
      ..restore();
  }

  final twig = Path()
    ..moveTo(18, 27)
    ..cubicTo(34, 17, 52, 17, 80, 30);
  c.drawPath(twig, Paint()..color = mono ? const Color(0xFFFFFFFF) : _twig..style = PaintingStyle.stroke..strokeWidth = 3.4..strokeCap = StrokeCap.round);
  leaf(const Offset(34, 21), 112, 34, 9, _leaf, _leafDark);
  leaf(const Offset(62, 22), 62, 35, 9, _leafDark, _leaf);
  leaf(const Offset(66, 23), -12, 24, 7, _leaf, _leafDark);
  leaf(const Offset(30, 22), 196, 20, 6.5, _leafDark, _leaf);
  c.drawPath(
    Path()
      ..moveTo(49, 20)
      ..cubicTo(51, 26, 50.5, 31, 50, 37),
    Paint()..color = mono ? const Color(0xFFFFFFFF) : _twig..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round,
  );
  final olive = Rect.fromCenter(center: const Offset(50, 58), width: 34, height: 45);
  c.drawOval(
    olive,
    mono ? fill(_leaf) : (Paint()..shader = Gradient.radial(const Offset(43, 48), 40, const [Color(0xFFF2CB6A), Color(0xFFD49B24), Color(0xFFA87212)], const [0, .5, 1])),
  );
  if (!mono) {
    c
      ..save()
      ..translate(43, 48)
      ..rotate(.35)
      ..drawOval(Rect.fromCenter(center: Offset.zero, width: 6, height: 12), Paint()..color = const Color(0x99FFF6DC))
      ..restore();
  }
  c.restore();
}

Future<void> _save(String path, int px, void Function(Canvas, double) f) async {
  final r = PictureRecorder();
  f(Canvas(r), px.toDouble());
  final img = await r.endRecording().toImage(px, px);
  final d = await img.toByteData(format: ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(d!.buffer.asUint8List());
}

void main() => testWidgets('icons', (t) async {
  await t.runAsync(() async {
    const ios = 'ios/Runner/Assets.xcassets/';
    final set = jsonDecode(File('${ios}AppIcon.appiconset/Contents.json').readAsStringSync()) as Map<String, dynamic>;
    for (final i in set['images'] as List) {
      final m = i as Map<String, dynamic>;
      final px = (double.parse((m['size'] as String).split('x')[0]) * int.parse((m['scale'] as String? ?? '1x')[0])).round();
      await _save('${ios}AppIcon.appiconset/${m['filename']}', px, (c, s) => _draw(c, s, art: .86));
    }
    for (final (n, k) in [('', 1), ('@2x', 2), ('@3x', 3)]) {
      await _save('${ios}LaunchImage.imageset/LaunchImage$n.png', 120 * k, (c, s) => _draw(c, s, ground: false));
    }
    const res = 'android/app/src/main/res/';
    for (final (d, k) in [('mdpi', 1.0), ('hdpi', 1.5), ('xhdpi', 2.0), ('xxhdpi', 3.0), ('xxxhdpi', 4.0)]) {
      await _save('${res}mipmap-$d/ic_launcher.png', (48 * k).round(), (c, s) {
        c.clipRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, s, s), Radius.circular(s * .22)));
        _draw(c, s, art: .86);
      });
      await _save('${res}mipmap-$d/ic_launcher_foreground.png', (108 * k).round(), (c, s) => _draw(c, s, ground: false, art: .56));
      await _save('${res}mipmap-$d/ic_launcher_mono.png', (108 * k).round(), (c, s) => _draw(c, s, ground: false, art: .56, mono: true));
      await _save('${res}drawable-$d/launch_olive.png', (96 * k).round(), (c, s) => _draw(c, s, ground: false));
    }
    await _save('build/icon.png', 512, (c, s) => _draw(c, s, art: .86));
    await _save('assets/icon.png', 256, (c, s) => _draw(c, s, art: .86));
  });
});
