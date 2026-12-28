import 'dart:async';
import 'dart:ui' show PathMetric;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/lesson.dart';
import '../../data/progress.dart';
import '../../data/published.dart';
import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../domain/config.dart';
import '../../domain/lesson.dart';
import '../../domain/quran/similar.dart';
import '../../domain/quran/text.dart';
import '../../domain/report.dart';
import '../../domain/srs.dart';
import '../../domain/understand.dart';
import '../../services/feedback.dart';
import '../understand/source_text.dart';
import 'draft.dart';
import 'stages.dart' show StageTitle;

/// Match words to meanings, then find the meaning of the ayah. One question at a time.
class CheckView extends ConsumerStatefulWidget {
  const CheckView({super.key, required this.r, required this.d, required this.save});
  final AyahRef r;
  final CheckDraft d;
  final VoidCallback save;
  @override
  ConsumerState<CheckView> createState() => _CheckState();
}

class _CheckState extends ConsumerState<CheckView> {
  Timer? _wait;
  CheckDraft get d => widget.d;

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  void _end(bool passed) {
    d
      ..done = true
      ..passed = passed;
    if (passed) ref.read(progressProvider.notifier).markUnderstood(widget.r);
    widget.save();
    setState(() {});
  }

  void _matched(LessonPlan plan) {
    widget.save();
    _wait = Timer(const Duration(milliseconds: 1300), () {
      if (!mounted) return;
      if (plan.pick == null) return _end(d.slips < CheckRules.slips);
      setState(() => d.matchDone = true);
      widget.save();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return TextSlot(ref.watch(lessonPlanProvider((r: widget.r, ar: context.isArabic, attempt: d.attempt))), (plan) {
      if (!plan.hasCheck) return StageTitle(l.checkTitle, l.checkNone);
      final match = plan.match;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedSwitcher(
            duration: context.motion(Motion.base),
            layoutBuilder: (now, before) => now ?? const SizedBox(),
            child: match != null && !d.matchDone && !d.done
                ? Column(
                    key: ValueKey('m${d.attempt}'), crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      StageTitle(l.matchTitle, l.matchHelp),
                      MatchBoard(r: widget.r, match: match, matched: d.matched, slips: d.slips, onChange: (m, s) {
                        d
                          ..matched = m
                          ..slips = s;
                        widget.save();
                      }, onDone: () => _matched(plan)),
                    ],
                  )
                : plan.pick == null
                ? const SizedBox()
                : Column(
                    key: ValueKey('p${d.attempt}'), crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      StageTitle(l.pickTitle, l.pickHelp),
                      PickMeaning(r: widget.r, options: plan.pick!, tried: d.tried, onChange: (t) {
                        d.tried = t;
                        widget.save();
                      }, onDone: (first) => _end(first && d.slips < CheckRules.slips)),
                    ],
                  ),
          ),
          AnimatedSize(
            duration: context.motion(Motion.base), curve: Motion.curve, alignment: Alignment.topCenter,
            child: !d.done
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Column(
                      children: [
                        if (d.passed)
                          Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.local_florist_rounded, color: context.c.progress), const SizedBox(width: 8), Flexible(child: Text(l.checkPassed, style: context.t.titleMedium!.copyWith(color: context.c.progress)))])
                        else
                          Text(l.checkAgainBody, textAlign: TextAlign.center, style: context.t.bodyLarge),
                        BayanButton(l.checkAgain, kind: ButtonKind.text, onTap: () {
                          d.restart();
                          widget.save();
                          setState(() {});
                        }),
                      ],
                    ),
                  ),
          ),
        ],
      );
    });
  }
}

/// Words on one side, meanings on the other. A right pair is tied by a thread
/// that draws itself; the words stay where they are.
class MatchBoard extends ConsumerStatefulWidget {
  const MatchBoard({super.key, required this.r, required this.match, required this.onDone, this.matched = const [], this.slips = 0, this.onChange});
  final AyahRef r;
  final WordMatch match;
  final List<int> matched;
  final int slips;
  final void Function(List<int> matched, int slips)? onChange;
  final VoidCallback onDone;
  @override
  ConsumerState<MatchBoard> createState() => _MatchState();
}

class _MatchState extends ConsumerState<MatchBoard> with TickerProviderStateMixin {
  late final _core = coreWords(ref.read(quranProvider).text(widget.r));
  late var _matched = [...widget.matched];
  late var _slips = widget.slips;
  int? _word, _meaning, _wrongWord, _wrongMeaning;
  var _wrongN = 0;
  final _left = <int, GlobalKey>{}, _right = <int, GlobalKey>{};
  final _threads = <int, AnimationController>{};
  final _board = GlobalKey();

  @override
  void initState() {
    super.initState();
    for (final w in widget.match.words) {
      _left[w] = GlobalKey();
      _right[w] = GlobalKey();
      _threads[w] = AnimationController(vsync: this, duration: Motion.slow, value: _matched.contains(w) ? 1 : 0);
    }
    if (_matched.length == widget.match.words.length) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? widget.onDone() : null);
  }

  @override
  void dispose() {
    for (final t in _threads.values) {
      t.dispose();
    }
    super.dispose();
  }

  void _tie(int w) {
    _matched = [..._matched, w];
    context.reduceMotion ? _threads[w]!.value = 1 : _threads[w]!.animateTo(1, curve: Motion.curve);
  }

  void _tap({int? word, int? meaning}) {
    if (_matched.contains(word ?? meaning)) return;
    setState(() {
      if (word != null) _word = _word == word ? null : word;
      if (meaning != null) _meaning = _meaning == meaning ? null : meaning;
    });
    Feel.light();
    final w = _word, m = _meaning;
    if (w == null || m == null) return;
    setState(() {
      _word = _meaning = null;
      if (w == m) {
        _tie(w);
      } else {
        _slips++;
        _wrongWord = w;
        _wrongMeaning = m;
        _wrongN++;
        // after a few slips the rest is shown
        if (_slips >= CheckRules.slips) {
          for (final x in widget.match.words) {
            if (!_matched.contains(x)) _tie(x);
          }
        }
      }
    });
    w == m ? Feel.play(Sfx.tap) : Feel.wrong();
    widget.onChange?.call(_matched, _slips);
    if (_matched.length == widget.match.words.length) {
      if (_slips < CheckRules.slips) Feel.correct();
      widget.onDone();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c, ar = context.isArabic;
    final List<List<String?>?>? all = ar ? ref.watch(wordMeaningsProvider(widget.r.surah)).value : ref.watch(glossProvider(widget.r.surah)).value;
    final meanings = all?[widget.r.ayah - 1];
    if (meanings == null) return const SizedBox(height: 200);
    Widget card(int w, bool isWord, Widget child) {
      final done = _matched.contains(w), on = (isWord ? _word : _meaning) == w;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Shake(
          trigger: (isWord ? _wrongWord : _wrongMeaning) == w ? _wrongN : 0,
          child: Pressable(
            onTap: done ? null : () => isWord ? _tap(word: w) : _tap(meaning: w), selected: on, sound: false,
            child: AnimatedContainer(
              key: isWord ? _left[w] : _right[w], duration: context.motion(Motion.base), alignment: isWord ? Alignment.center : AlignmentDirectional.centerStart,
              constraints: const BoxConstraints(minHeight: 60), padding: EdgeInsets.symmetric(horizontal: isWord ? 8 : 14, vertical: isWord ? 2 : 10),
              decoration: BoxDecoration(color: done ? c.progressSoft : (on ? c.highlight : c.card), borderRadius: BorderRadius.circular(16), border: Border.all(width: 2, color: on ? c.gold : Colors.transparent)),
              child: child,
            ),
          ),
        ),
      );
    }

    return Stack(
      key: _board,
      children: [
        Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _ThreadPainter(this, c.progress, Directionality.of(context))))),
        Row(
          children: [
            Expanded(
              flex: 5,
              child: Column(
                children: [
                  for (final w in widget.match.words)
                    card(w, true, FittedBox(fit: BoxFit.scaleDown, child: Text(_core[w], textDirection: TextDirection.rtl, style: verseStyle(context, 28)))),
                ],
              ),
            ),
            const SizedBox(width: 38),
            Expanded(
              flex: 8,
              child: Column(children: [for (final w in widget.match.shown) card(w, false, MeaningLabel(meanings[w]!, ar: ar, open: _matched.contains(w)))]),
            ),
          ],
        ),
      ],
    );
  }
}

/// Half of the Arabic meanings open by naming the word ("word: meaning"), which
/// would give the answer away. Returns how long that opening is: it is covered
/// during the exercise and shown once the pair is found, never cut.
int leadOf(String meaning) {
  final i = meaning.indexOf(':');
  return i > 0 && meaning.substring(0, i).trim().split(' ').length <= CheckRules.leadWords ? i : 0;
}

class MeaningLabel extends ConsumerWidget {
  const MeaningLabel(this.text, {super.key, required this.ar, this.open = false});
  final String text;
  final bool ar, open;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ar && !open ? leadOf(text) : 0;
    final style = ar ? proseStyle(context, ref, ar: true).copyWith(fontSize: 17, height: 1.6) : context.t.bodyLarge!.copyWith(fontWeight: FontWeight.w600);
    return Text.rich(
      TextSpan(children: [if (n > 0) TextSpan(text: text.substring(0, n), style: TextStyle(color: Colors.transparent, backgroundColor: context.c.line)), TextSpan(text: text.substring(n))]),
      textDirection: ar ? TextDirection.rtl : TextDirection.ltr, style: style, semanticsLabel: text.substring(n == 0 ? 0 : n + 1),
    );
  }
}

class _ThreadPainter extends CustomPainter {
  _ThreadPainter(this.s, this.color, this.dir) : super(repaint: Listenable.merge(s._threads.values.toList()));
  final _MatchState s;
  final Color color;
  final TextDirection dir;
  Rect? _rect(GlobalKey k) {
    final b = k.currentContext?.findRenderObject(), o = s._board.currentContext?.findRenderObject();
    if (b is! RenderBox || o is! RenderBox || !b.hasSize) return null;
    return b.localToGlobal(Offset.zero, ancestor: o) & b.size;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round..color = color;
    for (final e in s._threads.entries) {
      final v = e.value.value;
      if (v == 0) continue;
      final a = _rect(s._left[e.key]!), b = _rect(s._right[e.key]!);
      if (a == null || b == null) continue;
      final ltr = dir == TextDirection.ltr;
      final from = ltr ? a.centerRight : a.centerLeft, to = ltr ? b.centerLeft : b.centerRight, mid = (from.dx + to.dx) / 2;
      final path = Path()..moveTo(from.dx, from.dy)..cubicTo(mid, from.dy, mid, to.dy, to.dx, to.dy);
      for (final PathMetric m in path.computeMetrics()) {
        canvas.drawPath(m.extractPath(0, m.length * v), p);
      }
      canvas.drawCircle(from, 4, Paint()..color = color);
      if (v == 1) canvas.drawCircle(to, 4, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_ThreadPainter o) => true;
}

/// Which published meaning belongs to this ayah? The others belong to other ayahs of the surah.
class PickMeaning extends ConsumerStatefulWidget {
  const PickMeaning({super.key, required this.r, required this.options, required this.onDone, this.tried = const [], this.onChange});
  final AyahRef r;
  final List<int> options;

  /// Ayahs (0-based) chosen so far.
  final List<int> tried;
  final ValueChanged<List<int>>? onChange;

  /// Whether the first choice was right.
  final ValueChanged<bool> onDone;
  @override
  ConsumerState<PickMeaning> createState() => _PickState();
}

class _PickState extends ConsumerState<PickMeaning> {
  late var _tried = [...widget.tried];
  int get _right => widget.r.ayah - 1;
  bool get _done => _tried.contains(_right);

  void _choose(int i) {
    if (_done || _tried.contains(i)) return;
    setState(() => _tried = [..._tried, i]);
    widget.onChange?.call(_tried);
    if (i == _right) {
      Feel.correct();
      widget.onDone(_tried.length == 1);
    } else {
      Feel.wrong();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.c, q = ref.watch(quranProvider);
    final text = q.text(widget.r), n = splitWords(text).length;
    return TextSlot(ref.watch(meaningsProvider((surah: widget.r.surah, ar: context.isArabic))), (all) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VerseText(text, size: n > 40 ? 22 : 27, ayah: widget.r.ayah),
        const SizedBox(height: 14),
        for (final i in widget.options)
          () {
            final right = i == _right && _done, wrong = _tried.contains(i) && i != _right;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Shake(
                trigger: wrong ? 1 : 0,
                // the whole card can be touched; screen readers get the button in front of the text
                child: GestureDetector(
                  onTap: _done || wrong ? null : () => _choose(i), excludeFromSemantics: true,
                  child: AnimatedContainer(
                    duration: context.motion(Motion.base), padding: const EdgeInsetsDirectional.fromSTEB(2, 4, 14, 8),
                    decoration: BoxDecoration(color: right ? c.progressSoft : c.card, borderRadius: BorderRadius.circular(Gap.card), border: Border.all(width: 2, color: right ? c.progress : Colors.transparent)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconTap(right ? Icons.check_circle_rounded : (wrong ? Icons.remove_circle_outline_rounded : Icons.circle_outlined), label: l.chooseMeaning, color: right ? c.progress : c.inkSoft, size: 22, onTap: _done || wrong ? null : () => _choose(i)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: 9),
                              // fact, not judgement: where this meaning belongs
                              if (wrong) Text(context.d(l.belongsTo(i + 1)), style: context.t.bodySmall!.copyWith(color: c.goldInk, fontWeight: FontWeight.w700)),
                              SourceTextView(all[i]!, r: (surah: widget.r.surah, ayah: i + 1), field: ReportField.exercise, credit: false, lines: ProseRules.optionLines),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }(),
        CreditLine(all[_right]!.source, onReport: () => openReport(context, widget.r, ReportField.exercise)),
      ],
    ));
  }
}

/// Which words belong to this ayah, among ayahs that share the rest?
class ChallengeView extends ConsumerStatefulWidget {
  const ChallengeView({super.key, required this.r, required this.challenge, required this.onDone, this.done = false});
  final AyahRef r;
  final Challenge challenge;
  final bool done;
  final VoidCallback onDone;
  @override
  ConsumerState<ChallengeView> createState() => _ChallengeState();
}

class _ChallengeState extends ConsumerState<ChallengeView> {
  late final _tried = <int>[if (widget.done) widget.challenge.right];
  bool get _done => _tried.contains(widget.challenge.right);
  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.c, q = ref.watch(quranProvider), x = widget.challenge;
    final text = q.text(widget.r), next = x.kind == Likeness.same;
    String piece(Piece p) => sliceWords(splitWords(q.text(q.refAt(p.ayah))), p.from, p.to)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StageTitle(l.challengeTitle, next ? l.challengeNext : l.challengeWords),
        VerseText(
          text, size: splitWords(text).length > 30 ? 24 : 30, ayah: widget.r.ayah,
          covers: next || _done ? const {} : {for (var i = x.gap.from; i <= x.gap.to; i++) i},
          marks: next || !_done ? const {} : {for (var i = x.gap.from; i <= x.gap.to; i++) i},
        ),
        const SizedBox(height: 18),
        for (final (i, p) in x.options.indexed)
          () {
            final right = i == x.right && _done, wrong = _tried.contains(i) && i != x.right;
            final home = q.refAt(next ? p.ayah - 1 : p.ayah);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Shake(
                trigger: wrong ? 1 : 0,
                child: Pressable(
                  sound: false,
                  onTap: _done || wrong
                      ? null
                      : () {
                          setState(() => _tried.add(i));
                          i == x.right ? Feel.correct() : Feel.wrong();
                          if (i == x.right) widget.onDone();
                        },
                  child: AnimatedContainer(
                    duration: context.motion(Motion.base), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(color: right ? c.progressSoft : c.card, borderRadius: BorderRadius.circular(Gap.card), border: Border.all(width: 2, color: right ? c.progress : Colors.transparent)),
                    child: Column(
                      children: [
                        VerseText(piece(p), size: 26),
                        if (wrong || right || _done) Text(context.d('${q.surah(home.surah).name(context.isArabic)} ${home.surah}:${home.ayah}'), style: context.t.bodySmall),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }(),
        Align(alignment: AlignmentDirectional.centerEnd, child: IconTap(Icons.outlined_flag_rounded, label: l.reportIssue, size: 20, color: c.inkSoft, onTap: () => openReport(context, widget.r, ReportField.exercise))),
      ],
    );
  }
}

/// The check on its own, from Read mode.
class CheckPage extends ConsumerStatefulWidget {
  const CheckPage({super.key, required this.r});
  final AyahRef r;
  @override
  ConsumerState<CheckPage> createState() => _CheckPageState();
}

class _CheckPageState extends ConsumerState<CheckPage> {
  final _d = CheckDraft();
  @override
  Widget build(BuildContext context) {
    final s = ref.watch(quranProvider).surah(widget.r.surah);
    return Scaffold(
      appBar: BayanAppBar(close: true, title: context.d(context.l.readingFrom(s.name(context.isArabic), widget.r.ayah))),
      body: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 24), child: CheckView(r: widget.r, d: _d, save: () => setState(() {}))),
      bottomNavigationBar: _d.done ? SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 12), child: BayanButton(context.l.done, onTap: () => Navigator.pop(context)))) : null,
    );
  }
}

void openCheck(BuildContext context, AyahRef r) => Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => CheckPage(r: r)));
