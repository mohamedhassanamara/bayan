import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/clock.dart';
import '../../data/published.dart';
import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/tree.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../domain/config.dart';
import '../../domain/orchard.dart';
import '../../domain/quran/text.dart';
import '../../domain/report.dart';
import '../../domain/srs.dart';
import '../../services/content_pack.dart';
import '../../services/reports.dart';
import '../learn/learn_screen.dart';
import '../more/about_screen.dart' show versionProvider;

/// Tell us what is wrong, about one ayah or about the app.
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key, this.ayah, this.field, this.part, this.work, this.sum});
  final AyahRef? ayah;
  final ReportField? field;

  /// The exact text the reader was looking at.
  final String? part, work, sum;
  @override
  ConsumerState<ReportScreen> createState() => _ReportState();
}

class _ReportState extends ConsumerState<ReportScreen> {
  late AyahRef? _r = widget.ayah;
  late ReportField? _field = widget.field;
  var _app = false, _more = false, _busy = false;
  late String? _part = widget.part, _work = widget.work, _sum = widget.sum;
  String? _problem;
  (Report, bool)? _done;
  final _text = TextEditingController(), _fix = TextEditingController(), _source = TextEditingController(), _contact = TextEditingController();

  @override
  void dispose() {
    for (final c in [_text, _fix, _source, _contact]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _ready => _app || (_r != null && _field != null);

  Future<void> _choose() async {
    final r = await showBayanSheet<AyahRef>(context, title: context.l.reportChooseAyah, builder: (_) => const _AyahPicker());
    if (r == null || !mounted) return;
    setState(() {
      _r = r;
      _part = _work = _sum = null;
    });
  }

  /// The published text behind this kind of report, as the app holds it now.
  Future<(String?, String?)> _inApp() async {
    final r = _r;
    if (r == null) return (null, null);
    try {
      SourceText? t;
      switch (_field) {
        case ReportField.meaning:
          t = (await ref.read(meaningsProvider((surah: r.surah, ar: context.isArabic)).future))[r.ayah - 1];
        case ReportField.words:
          final w = int.tryParse(_part?.split(':').last ?? '');
          final list = (await ref.read(wordMeaningsProvider(r.surah).future))[r.ayah - 1];
          if (w == null || list == null) return ((await ref.read(sourcesProvider.future)).edition('word-meanings'), null);
          t = (await ref.read(sourcesProvider.future)).text('word-meanings', '${r.surah}:${r.ayah}', list[w]);
        case ReportField.benefits:
          final b = (await ref.read(benefitsProvider.future))[ref.read(quranProvider).pageOf(r) - 1];
          final n = _part?.split(':').last;
          if (n == null) return ((await ref.read(sourcesProvider.future)).edition('page-benefits'), null);
          t = b.firstWhere((x) => x.key.endsWith('/$n'));
        case ReportField.surah:
          final i = await ref.read(surahInfoProvider(r.surah).future);
          if (_part == null) return ((await ref.read(sourcesProvider.future)).edition('surah-info'), null);
          t = [i.goals, i.names, i.revelation, i.virtues].nonNulls.firstWhere((x) => x.key.endsWith('/$_part'));
        default:
          return (null, null);
      }
      return (t?.edition, t?.sum);
    } on Object {
      return (null, null);
    }
  }

  Future<void> _send() async {
    final l = context.l, lang = context.isArabic ? 'ar' : 'en';
    final version = await ref.read(versionProvider.future).catchError((_) => '');
    if (!mounted) return;
    if (!_app && _sum == null) {
      final (work, sum) = await _inApp();
      _work = work ?? _work;
      _sum = sum;
    }
    if (!mounted) return;
    final r = Report(
      ref: newReference(), created: ref.read(nowProvider)(), lang: lang, app: version, content: ref.read(contentVersionProvider),
      text: _text.text.trim(), surah: _app ? null : _r!.surah, ayah: _app ? null : _r!.ayah, field: _app ? null : _field, part: _app ? null : _part, work: _app ? null : _work, sum: _app ? null : _sum,
      fix: _fix.text.trim(), source: _source.text.trim(), contact: _contact.text.trim(),
    );
    if (r.problem != null) return setState(() => _problem = l.reportTooShort);
    final queue = ref.read(reportQueueProvider);
    if (!await queue.isNew(r)) {
      if (mounted) setState(() => _problem = l.reportAlready);
      return;
    }
    if (!mounted) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _busy = true);
    final sent = await queue.add(r);
    if (mounted) {
      setState(() {
        _busy = false;
        _done = (r, sent);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: BayanAppBar(title: l.reportIssue),
      body: AnimatedSwitcher(duration: context.motion(Motion.base), child: _done == null ? _form(context) : _Sent(key: const ValueKey('sent'), report: _done!.$1, sent: _done!.$2)),
    );
  }

  Widget _form(BuildContext context) {
    final l = context.l, c = context.c;
    final names = {
      ReportField.text: l.reportFText, ReportField.tajweed: l.reportFTajweed, ReportField.translation: l.reportFTranslation, ReportField.meaning: l.reportFMeaning,
      ReportField.words: l.reportFWords, ReportField.benefits: l.reportFBenefits, ReportField.surah: l.reportFSurah, ReportField.audio: l.reportFAudio, ReportField.similar: l.reportFSimilar, ReportField.exercise: l.reportFExercise,
    };
    // nested size animations of no length get stuck, so without motion there are none
    Widget grow(bool open, Widget child) => context.reduceMotion ? (open ? child : const SizedBox(width: double.infinity)) : AnimatedSize(duration: context.motion(Motion.base), curve: Motion.curve, alignment: Alignment.topCenter, child: open ? child : const SizedBox(width: double.infinity));
    Widget input(TextEditingController t, String hint, int max, {TextInputType? type}) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: TextField(controller: t, maxLength: max, minLines: 1, maxLines: type == null ? 4 : 1, keyboardType: type, decoration: InputDecoration(hintText: hint, counterText: '')),
    );
    return ListView(
      key: const ValueKey('form'),
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 40),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        Segmented<bool>(values: {false: l.reportAboutAyah, true: l.reportAboutApp}, value: _app, onChanged: (v) => setState(() => _app = v)),
        const SizedBox(height: 16),
        grow(!_app, Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_r == null)
              BayanButton(l.reportChooseAyah, icon: Icons.menu_book_rounded, kind: ButtonKind.soft, onTap: _choose)
            else
              _AyahPanel(r: _r!, onChange: _choose),
            grow(true, Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionTitle(l.reportWhat),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: [
                    for (final f in names.keys)
                      Pill(names[f]!, selected: _field == f, onTap: () => setState(() {
                        _field = f;
                        _part = _work = _sum = null;
                      })),
                    Pill(l.reportFApp, onTap: () => setState(() => _app = true)),
                  ],
                ),
                if (_work case final w? when !_app)
                  if (ref.watch(sourcesProvider).value?.all[w.split('@').first] case final src?) Padding(padding: const EdgeInsets.only(top: 10), child: Text('${src.work(context.isArabic)} · ${l.creditVersion} ${src.version}', style: context.t.bodySmall)),
                if (_r != null) grow(const {ReportField.text, ReportField.tajweed, ReportField.words}.contains(_field), _Words(r: _r!, glosses: _field == ReportField.words, value: _part, onPick: (p) => setState(() => (_part = _part == p ? null : p, _work = null, _sum = null)))),
              ],
            )),
          ],
        )),
        grow(_ready, Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionTitle(l.reportDescribe),
            TextField(
              controller: _text, minLines: 4, maxLines: 10, maxLength: ReportLimits.text,
              onChanged: (_) => _problem == null ? null : setState(() => _problem = null),
              decoration: InputDecoration(hintText: _app ? l.reportAppHint : l.reportDescribeHint, counterText: ''),
            ),
            if (!_app) grow(!_more, Align(alignment: AlignmentDirectional.centerStart, child: BayanButton(l.reportMore, kind: ButtonKind.text, dense: true, expand: false, onTap: () => setState(() => _more = true)))),
            grow(_more && !_app, Column(children: [input(_fix, l.reportFix, ReportLimits.fix), input(_source, l.reportSource, ReportLimits.source)])),
            grow(_more || _app, input(_contact, l.reportContact, ReportLimits.contact, type: TextInputType.emailAddress)),
            const SizedBox(height: 14),
            grow(_problem != null, Padding(padding: const EdgeInsets.only(bottom: 12), child: Semantics(liveRegion: true, child: Text(_problem ?? '', style: context.t.bodyLarge!.copyWith(color: c.goldInk))))),
            BayanButton(l.reportSend, busy: _busy, onTap: _busy ? null : _send),
            const SizedBox(height: 12),
            Text(l.reportPrivacy, textAlign: TextAlign.center, style: context.t.bodySmall),
          ],
        )),
      ],
    );
  }
}

class _AyahPanel extends ConsumerWidget {
  const _AyahPanel({required this.r, required this.onChange});
  final AyahRef r;
  final VoidCallback onChange;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = ref.watch(quranProvider);
    final text = q.text(r);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(context.d('${q.surah(r.surah).name(context.isArabic)} ${r.surah}:${r.ayah}'), style: context.t.titleMedium)),
              BayanButton(context.l.reportChange, kind: ButtonKind.text, dense: true, expand: false, onTap: onChange),
            ],
          ),
          VerseText(text, size: coreWords(text).length > 30 ? 22 : 26, ayah: r.ayah),
          const SizedBox(height: 6),
          Text(ref.watch(translationProvider).value?[r.surah - 1][r.ayah - 1] ?? '', textDirection: TextDirection.ltr, style: context.t.bodyLarge),
        ],
      ),
    );
  }
}

/// The words of the ayah, to point at one.
class _Words extends ConsumerWidget {
  const _Words({required this.r, required this.glosses, required this.value, required this.onPick});
  final AyahRef r;
  final bool glosses;
  final String? value;
  final ValueChanged<String> onPick;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final words = coreWords(ref.watch(quranProvider).text(r));
    final all = ref.watch(glossProvider(r.surah)).value;
    final info = glosses && !context.isArabic && all != null ? all[r.ayah - 1] : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(padding: const EdgeInsets.only(top: 18, bottom: 10), child: Text(context.l.reportPickWord, style: context.t.bodySmall)),
        Wrap(
          textDirection: TextDirection.rtl, spacing: 8, runSpacing: 8,
          children: [
            for (final (i, w) in words.indexed)
              Pressable(
                selected: value == 'word:$i', onTap: () => onPick('word:$i'),
                child: AnimatedContainer(
                  duration: context.motion(Motion.quick),
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                  decoration: BoxDecoration(color: value == 'word:$i' ? c.goldSoft : c.card, borderRadius: BorderRadius.circular(14)),
                  child: Column(
                    children: [
                      Text(w, textDirection: TextDirection.rtl, style: verseStyle(context, 24, height: 1.9)),
                      if (info?[i] case final g?) Text(g, textDirection: TextDirection.ltr, style: context.t.bodySmall),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _AyahPicker extends ConsumerStatefulWidget {
  const _AyahPicker();
  @override
  ConsumerState<_AyahPicker> createState() => _AyahPickerState();
}

class _AyahPickerState extends ConsumerState<_AyahPicker> {
  int? _s;
  @override
  Widget build(BuildContext context) {
    final s = _s == null ? null : ref.watch(quranProvider).surah(_s!);
    return AnimatedSwitcher(
      duration: context.motion(Motion.base),
      child: s == null
          ? SurahPicker(key: const ValueKey(0), courseFirst: false, onPick: (n) => setState(() => _s = n))
          : Column(
              key: ValueKey(_s), crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [IconTap(Icons.arrow_back_rounded, label: context.l.chooseSurah, onTap: () => setState(() => _s = null)), const SizedBox(width: 8), Expanded(child: Text('${s.name(context.isArabic)}, ${context.d(context.l.reportAyahOf(s.count))}', style: context.t.titleMedium))]),
                const SizedBox(height: 10),
                GridView.extent(
                  maxCrossAxisExtent: 64, mainAxisSpacing: 8, crossAxisSpacing: 8, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (var a = 1; a <= s.count; a++)
                      Pressable(
                        onTap: () => Navigator.pop(context, (surah: _s!, ayah: a)),
                        child: DecoratedBox(decoration: BoxDecoration(color: context.c.card, borderRadius: BorderRadius.circular(14)), child: Center(child: Text(context.d(a), style: context.t.titleMedium))),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _Sent extends StatelessWidget {
  const _Sent({super.key, required this.report, required this.sent});
  final Report report;
  final bool sent;
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const ExcludeSemantics(child: SizedBox(height: 170, width: 200, child: TreeView(surah: 108, slots: [], states: <SlotState>[]))),
            const SizedBox(height: 22),
            Semantics(liveRegion: true, child: Text(l.reportThanks, textAlign: TextAlign.center, style: context.t.titleLarge)),
            const SizedBox(height: 10),
            Text(sent ? l.reportSentBody : (ReportConfig.ready ? l.reportSavedBody : l.reportClosedBody), textAlign: TextAlign.center, style: context.t.bodyLarge),
            const SizedBox(height: 22),
            Pressable(
              onTap: () {
                Clipboard.setData(ClipboardData(text: report.ref));
                toast(context, l.reportCopied);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: BoxDecoration(color: context.c.goldSoft, borderRadius: BorderRadius.circular(18)),
                child: Column(children: [Text(l.reportNumber, style: context.t.bodySmall), Text(report.ref, textDirection: TextDirection.ltr, style: context.t.headlineSmall!.copyWith(color: context.c.goldInk, letterSpacing: 1.5))]),
              ),
            ),
            const SizedBox(height: 28),
            BayanButton(l.done, onTap: () => Navigator.maybePop(context)),
          ],
        ),
      ),
    );
  }
}
