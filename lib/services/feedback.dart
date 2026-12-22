import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:just_audio/just_audio.dart';

enum Sfx { tap, wrong, correct, stage, complete, bloom, streak }

/// Small sounds and haptics. Set up once in main(); does nothing in tests.
abstract final class Feel {
  static bool sounds = true;
  static bool haptics = true;
  static double volume = .7;

  /// True while a recitation plays: nothing may sound over it.
  static bool reciting = false;
  static final _players = <Sfx, AudioPlayer>{};
  static bool _ready = false;

  static Future<void> init() async {
    _ready = true;
    for (final s in Sfx.values) {
      final p = AudioPlayer(handleInterruptions: false, handleAudioSessionActivation: false, androidApplyAudioAttributes: false);
      _players[s] = p;
      try {
        await p.setAsset('assets/sounds/${s.name}.wav');
      } on Exception {
        _players.remove(s);
      }
    }
  }

  static void play(Sfx s, {bool force = false}) {
    if (!_ready || (!sounds && !force) || reciting) return;
    final p = _players[s];
    if (p == null) return;
    unawaited(() async {
      try {
        await p.setVolume(volume * (s == Sfx.tap ? .55 : 1));
        await p.seek(Duration.zero);
        await p.play();
      } on Exception {
        // a missing sound is never worth an error
      }
    }());
  }

  static void _h(Future<void> Function() f) {
    if (haptics && _ready) unawaited(f());
  }

  static void tap(BuildContext _) => play(Sfx.tap);
  static void pick(BuildContext _) => _h(HapticFeedback.selectionClick);
  static void light() => _h(HapticFeedback.lightImpact);
  static void medium() => _h(HapticFeedback.mediumImpact);
  static void heavy() => _h(HapticFeedback.heavyImpact);
  static void wrong() {
    play(Sfx.wrong);
    _h(HapticFeedback.mediumImpact);
  }

  static void correct() {
    play(Sfx.correct);
    _h(HapticFeedback.lightImpact);
  }
}
