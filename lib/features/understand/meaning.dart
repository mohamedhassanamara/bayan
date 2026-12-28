import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/published.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../domain/report.dart';
import '../../domain/srs.dart';
import 'source_text.dart';

/// Al-Mukhtasar for one ayah: in the interface language, with the Arabic one tap away in English.
class MeaningView extends ConsumerStatefulWidget {
  const MeaningView({super.key, required this.r, this.collapse = true});
  final AyahRef r;
  final bool collapse;
  @override
  ConsumerState<MeaningView> createState() => _MeaningState();
}

class _MeaningState extends ConsumerState<MeaningView> {
  var _arabic = false;
  @override
  Widget build(BuildContext context) {
    final r = widget.r, ar = context.isArabic || _arabic;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSwitcher(
          duration: context.motion(Motion.base),
          layoutBuilder: (now, before) => Stack(alignment: Alignment.topCenter, children: [...before, ?now]),
          child: KeyedSubtree(
            key: ValueKey(ar),
            child: TextSlot(ref.watch(meaningsProvider((surah: r.surah, ar: ar))), (v) {
              final t = v[r.ayah - 1];
              return t == null ? const SizedBox(width: double.infinity) : SourceTextView(t, r: r, field: ReportField.meaning, collapse: widget.collapse);
            }),
          ),
        ),
        if (!context.isArabic)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Pill(_arabic ? 'English' : 'العربية', icon: Icons.translate_rounded, onTap: () => setState(() => _arabic = !_arabic)),
          ),
      ],
    );
  }
}
