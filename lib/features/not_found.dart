import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design/tree.dart';
import '../design/widgets.dart';
import '../domain/orchard.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const BayanAppBar(),
    body: EmptyState(
      art: const TreeView(surah: 108, slots: [], states: <SlotState>[]),
      title: context.l.notFoundTitle, body: context.l.notFoundBody, action: context.l.goHome, onAction: () => context.go('/home'),
    ),
  );
}
