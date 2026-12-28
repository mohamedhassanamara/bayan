import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/published.dart';
import '../../data/settings.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../domain/config.dart';
import '../../domain/published.dart';
import '../../domain/report.dart';
import '../../domain/srs.dart';

const _arabic = [17.0, 19.0, 22.0, 26.0], _latin = [15.0, 17.0, 19.0, 23.0];

/// Explanations never use the Quran font, so nobody takes them for the Quran.
TextStyle proseStyle(BuildContext context, WidgetRef ref, {required bool ar}) {
  final i = ref.pref(Prefs.textSize).clamp(0, 3);
  return context.t.bodyLarge!.copyWith(
    fontFamily: ar ? 'IBM Plex Sans Arabic' : 'Plus Jakarta Sans', fontFamilyFallback: [ar ? 'Plus Jakarta Sans' : 'IBM Plex Sans Arabic'],
    fontSize: ar ? _arabic[i] : _latin[i], height: ar ? 1.95 : 1.62, letterSpacing: 0, color: context.c.ink,
  );
}

InlineSpan _span(BuildContext context, TextRun r, TextStyle base) => TextSpan(
  text: r.text,
  style: switch (r.kind) {
    RunKind.plain => null,
    RunKind.term => TextStyle(fontWeight: FontWeight.w700, color: context.c.progress),
    RunKind.quote => const TextStyle(fontWeight: FontWeight.w600),
    RunKind.note => TextStyle(fontSize: math.max(13, base.fontSize! * .76), color: context.c.inkSoft),
  },
);

/// One paragraph of a published text.
class ProseBlock extends ConsumerWidget {
  const ProseBlock(this.block, {super.key, required this.ar});
  final TextBlock block;
  final bool ar;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final base = proseStyle(context, ref, ar: ar);
    return Padding(
      padding: EdgeInsets.only(top: block.heading ? 14 : 0, bottom: base.fontSize! * .55),
      child: Text.rich(
        TextSpan(children: [for (final r in block.runs) _span(context, r, base)]),
        textDirection: ar ? TextDirection.rtl : TextDirection.ltr, locale: Locale(ar ? 'ar' : 'en'),
        style: block.heading ? base.copyWith(fontWeight: FontWeight.w700) : base,
      ),
    );
  }
}

/// A published text with its credit. Long ones open with "Read more"; nothing is ever cut.
class SourceTextView extends ConsumerStatefulWidget {
  const SourceTextView(this.text, {super.key, required this.r, required this.field, this.part, this.title, this.credit = true, this.collapse = true, this.lines = ProseRules.lines});
  final SourceText text;

  /// Where it belongs, for a report.
  final AyahRef r;
  final ReportField field;
  final String? part;

  /// Name of the page a very long text opens on.
  final String? title;
  final bool credit, collapse;

  /// Lines in sight before "Read more".
  final int lines;
  @override
  ConsumerState<SourceTextView> createState() => _SourceTextState();
}

class _SourceTextState extends ConsumerState<SourceTextView> {
  var _open = false;
  @override
  Widget build(BuildContext context) {
    final l = context.l, t = widget.text, ar = t.source.lang == 'ar';
    final long = widget.collapse && t.raw.length > (widget.lines < ProseRules.lines ? ProseRules.optionCollapse : ProseRules.collapse);
    final page = t.raw.length > ProseRules.page;
    final base = proseStyle(context, ref, ar: ar);
    // a very long text is only laid out in full on its own page
    final blocks = page ? t.blocks.take(4).toList() : t.blocks;
    final body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final b in blocks) ProseBlock(b, ar: ar)]);
    final height = MediaQuery.textScalerOf(context).scale(base.fontSize!) * base.height! * widget.lines;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!long)
          body
        else ...[
          AnimatedSize(
            duration: context.motion(Motion.slow), curve: Motion.curve, alignment: Alignment.topCenter,
            child: _open
                ? body
                : ShaderMask(
                    shaderCallback: (r) => const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.white, Colors.white, Color(0x00FFFFFF)], stops: [0, .72, 1]).createShader(r),
                    blendMode: BlendMode.dstIn,
                    child: ConstrainedBox(constraints: BoxConstraints(maxHeight: height), child: SingleChildScrollView(physics: const NeverScrollableScrollPhysics(), child: body)),
                  ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: BayanButton(
              _open ? l.readLess : l.readMore, kind: ButtonKind.text, dense: true, expand: false, color: context.c.progress,
              onTap: () => page ? Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => TextPage(widget.text, r: widget.r, field: widget.field, part: widget.part, title: widget.title))) : setState(() => _open = !_open),
            ),
          ),
        ],
        if (widget.credit) SourceLine(t, r: widget.r, field: widget.field, part: widget.part),
      ],
    );
  }
}

/// A very long text on a page of its own, built paragraph by paragraph.
class TextPage extends ConsumerWidget {
  const TextPage(this.text, {super.key, required this.r, required this.field, this.part, this.title});
  final SourceText text;
  final AyahRef r;
  final ReportField field;
  final String? part, title;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = text.blocks;
    return Scaffold(
      appBar: BayanAppBar(title: title ?? text.source.work(context.isArabic), actions: const [TextSizeButton()]),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Scrollbar(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
              itemCount: b.length + 1,
              itemBuilder: (_, i) => i < b.length ? ProseBlock(b[i], ar: text.source.lang == 'ar') : SourceLine(text, r: r, field: field, part: part),
            ),
          ),
        ),
      ),
    );
  }
}

class TextSizeButton extends ConsumerWidget {
  const TextSizeButton({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => IconTap(Icons.format_size_rounded, label: context.l.explanationSize, onTap: () => showBayanSheet<void>(context, title: context.l.explanationSize, builder: (_) => const TextSizePicker()));
}

class TextSizePicker extends ConsumerWidget {
  const TextSizePicker({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Segmented(values: const {0: 'S', 1: 'M', 2: 'L', 3: 'XL'}, value: ref.pref(Prefs.textSize), onChanged: (v) => ref.put(Prefs.textSize, v));
}

/// "Arabic only", for a text its publisher has not translated.
class ArabicOnly extends StatelessWidget {
  const ArabicOnly({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(color: context.c.card, borderRadius: BorderRadius.circular(10)),
    child: Text(context.l.arabicOnly, style: context.t.bodySmall),
  );
}

/// The name of the work, tappable for the full credit, and the report button.
class SourceLine extends ConsumerWidget {
  const SourceLine(this.text, {super.key, required this.r, required this.field, this.part});
  final SourceText text;
  final AyahRef r;
  final ReportField field;
  final String? part;
  @override
  Widget build(BuildContext context, WidgetRef ref) => CreditLine(text.source, onReport: () => openReport(context, r, field, part: part, work: text.edition, sum: text.sum));
}

void openReport(BuildContext context, AyahRef r, ReportField field, {String? part, String? work, String? sum}) {
  final router = GoRouter.of(context), nav = Navigator.of(context, rootNavigator: true);
  // sheets and text pages lie above the pages the router knows
  nav.popUntil((x) => x.settings is Page || x.isFirst);
  router.push(Uri(path: '/report', queryParameters: {'s': '${r.surah}', 'a': '${r.ayah}', 'field': field.name, 'part': ?part, 'work': ?work, 'sum': ?sum}).toString());
}

class CreditLine extends StatelessWidget {
  const CreditLine(this.source, {super.key, this.onReport});
  final SourceInfo source;
  final VoidCallback? onReport;
  @override
  Widget build(BuildContext context) {
    final l = context.l, ar = context.isArabic;
    return Row(
      children: [
        Expanded(
          child: Pressable(
            label: '${l.sourceLabel}: ${source.work(ar)}', onTap: () => showCredit(context, source),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  Icon(Icons.menu_book_rounded, size: 16, color: context.c.inkSoft),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Wrap(
                      spacing: 8, runSpacing: 2, crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(source.work(ar), style: context.t.bodySmall!.copyWith(decoration: TextDecoration.underline, decorationColor: context.c.line)),
                        if (source.lang == 'ar' && !ar) const ArabicOnly(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (onReport != null) IconTap(Icons.outlined_flag_rounded, label: l.reportIssue, size: 20, color: context.c.inkSoft, onTap: onReport),
      ],
    );
  }
}

Future<void> showCredit(BuildContext context, SourceInfo s) => showBayanSheet<void>(context, title: s.work(context.isArabic), builder: (_) => CreditBody(s));

/// Work, author, publisher, version, licence and what the app changed.
class CreditBody extends StatelessWidget {
  const CreditBody(this.s, {super.key});
  final SourceInfo s;
  @override
  Widget build(BuildContext context) {
    final l = context.l, ar = context.isArabic;
    Widget row(String k, String v) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(k, style: context.t.bodySmall), Text(v, style: context.t.bodyLarge)]),
    );
    Widget link(String t, String url) => Pill(t, icon: Icons.open_in_new_rounded, onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (s.author(ar) case final a?) row(l.creditAuthor, a),
        row(l.creditPublisher, s.publisher(ar)),
        if (s.version case final v?) row(l.creditVersion, v),
        row(l.creditLicence, s.licence == 'Terms of the source' ? l.creditTerms : s.licence),
        row(l.creditChanges, s.changes(ar) ?? l.creditChangesBody),
        if (s.licence.startsWith('CC BY')) row(l.creditLine, '${s.work(ar)}, ${s.publisher(ar)}, ${s.url}, ${s.licence}'),
        Wrap(spacing: 8, runSpacing: 8, children: [link(l.creditLicence, s.licenceUrl), link(l.creditOpen, s.url)]),
      ],
    );
  }
}

/// A quiet line while a text loads, and nothing when the source has none.
class TextSlot<T> extends StatelessWidget {
  const TextSlot(this.value, this.build_, {super.key});
  final AsyncValue<T> value;
  final Widget Function(T v) build_;
  @override
  Widget build(BuildContext context) => switch (value) {
    AsyncData(:final value) => build_(value),
    AsyncError() => Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(context.l.textMissing, style: context.t.bodySmall)),
    _ => const SizedBox(height: 120, width: double.infinity),
  };
}

