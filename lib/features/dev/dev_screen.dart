import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/clock.dart';
import '../../data/settings.dart';
import '../../design/widgets.dart';

/// Debug builds only: move the date forward and look at components.
class DevScreen extends ConsumerWidget {
  const DevScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.pref(Prefs.devDays);
    return Scaffold(
      appBar: const BayanAppBar(title: 'Developer'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('App date: ${ref.watch(todayProvider)}  (+$d)'),
          const SizedBox(height: 12),
          for (final n in const [1, 7, 30]) Padding(padding: const EdgeInsets.only(bottom: 8), child: BayanButton('+$n days', kind: ButtonKind.soft, onTap: () => ref.put(Prefs.devDays, d + n))),
          BayanButton('Back to today', kind: ButtonKind.text, onTap: () => ref.put(Prefs.devDays, 0)),
          BayanButton('Gallery', kind: ButtonKind.soft, onTap: () => context.push('/dev/gallery')),
          BayanButton('Show onboarding again', kind: ButtonKind.text, onTap: () {
            ref.put(Prefs.onboarded, false);
            context.go('/welcome');
          }),
        ],
      ),
    );
  }
}
