import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/clock.dart';
import '../../data/commentary.dart';
import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/tree.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../domain/commentary.dart';
import '../../domain/config.dart';
import '../../domain/orchard.dart';
import '../../domain/quran/text.dart';
import '../../domain/report.dart';
import '../../domain/srs.dart';
import '../../services/content_pack.dart';
import '../../services/reports.dart';
import '../learn/learn_screen.dart';
import '../lesson/commentary_view.dart';
import '../more/about_screen.dart' show versionProvider;

/// Tell us what is wrong, about one ayah or about the app.
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key, this.ayah, this.field});
  final AyahRef? ayah;
  final ReportField? field;
  @override
  ConsumerState<ReportScreen> createState() => _ReportState();
}

class _ReportState extends ConsumerState<ReportScreen> {
  late AyahRef? _r = widget.ayah;
  late ReportField? _field = widget.field;
  var _app = false, _more = false, _busy = false;
  String? _part, _problem;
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
      _part = null;
    });
  }

  Future<void> _send() async {
    final l = context.l, lang = context.isArabic ? 'ar' : 'en';
    final version = await ref.read(versionProvider.future).catchError((_) => '');
    if (!mounted) return;
    final r = Report(
      ref: newReference(), created: ref.read(nowProvider)(), lang: lang, app: version, content: ref.read(contentVersionProvider),
      text: _text.text.trim(), surah: _app ? null : _r!.surah, ayah: _app ? null : _r!.ayah, field: _app ? null : _field, part: _app ? null : _part,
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
      ReportField.text: l.reportFText, ReportField.tajweed: l.reportFTajweed, ReportField.translation: l.reportFTranslation, ReportField.words: l.reportFWords,
      ReportField.commentary: l.reportFCommentary, ReportField.audio: l.reportFAudio, ReportField.other: l.reportFOther,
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
                    for (final f in ReportField.values)
                      Pill(names[f]!, selected: _field == f, onTap: () => setState(() {
                        _field = f;
                        _part = null;
                      })),
                  ],
                ),
                if (_r != null) grow(const {ReportField.text, ReportField.tajweed, ReportField.words}.contains(_field), _Words(r: _r!, glosses: _field == ReportField.words, value: _part, onPick: (p) => setState(() => _part = _part == p ? null : p))),
                if (_r != null) grow(_field == ReportField.commentary, _Parts(r: _r!, value: _part, onPick: (p) => setState(() => _part = _part == p ? null : p))),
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
    final all = ref.watch(wordInfoProvider(r.surah)).value;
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
                      if (info?[i].gloss case final g?) Text(g, textDirection: TextDirection.ltr, style: context.t.bodySmall),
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

/// The exact commentary of the ayah, part by part.
class _Parts extends ConsumerWidget {
  const _Parts({required this.r, required this.value, required this.onPick});
  final AyahRef r;
  final String? value;
  final ValueChanged<String> onPick;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, ar = context.isArabic, c = context.c;
    final async = ref.watch(cardProvider((surah: r.surah, ayah: r.ayah)));
    final card = async.value;
    if (card == null) return Padding(padding: const EdgeInsets.only(top: 18), child: Text(async.isLoading ? '' : l.reportNoCard, style: context.t.bodyLarge));
    final parts = <(String, String, Bi?)>[
      ('theme', l.themeLabel, card.theme), ('note', l.languageNote, card.note), ('similar', l.similarNote, card.similar), ('reflection', l.reflectionLabel, card.reflection),
      ('action', l.reportPAction, card.action), ('prayer', l.reportPPrayer, card.prayer),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(padding: const EdgeInsets.only(top: 18, bottom: 10), child: Text(l.reportPickPart, style: context.t.bodySmall)),
        for (final (id, name, b) in parts)
          if (b != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Pressable(
                scale: .99, selected: value == id, onTap: () => onPick(id),
                child: AnimatedContainer(
                  duration: context.motion(Motion.quick), width: double.infinity, padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  decoration: BoxDecoration(color: value == id ? c.goldSoft : c.card, borderRadius: BorderRadius.circular(16)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, style: context.t.bodySmall), const SizedBox(height: 2), QuotedText(b.of(ar))]),
                ),
              ),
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
