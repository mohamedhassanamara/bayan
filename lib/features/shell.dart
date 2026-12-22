import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design/tokens.dart';
import '../design/widgets.dart';

/// Five tabs. Pages keep their state and cross-fade.
class ShellScreen extends ConsumerWidget {
  const ShellScreen({super.key, required this.shell, required this.children});
  final StatefulNavigationShell shell;
  final List<Widget> children;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final items = [
      (Icons.home_outlined, Icons.home_rounded, l.navHome),
      (Icons.route_outlined, Icons.route_rounded, l.navLearn),
      (Icons.menu_book_outlined, Icons.menu_book_rounded, l.navRead),
      (Icons.nature_outlined, Icons.nature_rounded, l.navGarden),
      (Icons.grid_view_outlined, Icons.grid_view_rounded, l.navMore),
    ];
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // The open tab is painted last: a faded-out page keeps its layer, and the topmost one picks the status bar colour.
          for (final i in [for (var i = 0; i < children.length; i++) if (i != shell.currentIndex) i, shell.currentIndex])
            IgnorePointer(
              key: ValueKey(i),
              ignoring: i != shell.currentIndex,
              child: ExcludeSemantics(
                excluding: i != shell.currentIndex,
                child: TickerMode(
                  enabled: i == shell.currentIndex,
                  child: AnimatedOpacity(
                    opacity: i == shell.currentIndex ? 1 : 0, duration: context.motion(Motion.quick),
                    // Home and Garden have a sky and choose for themselves.
                    child: AnnotatedRegion<SystemUiOverlayStyle>(value: context.c.page.computeLuminance() > .4 ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light, child: children[i]),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: NavBar(
        items: items.take(children.length).toList(), index: shell.currentIndex,
        onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
      ),
    );
  }
}

class NavBar extends StatelessWidget {
  const NavBar({super.key, required this.items, required this.index, required this.onTap});
  final List<(IconData, IconData, String)> items;
  final int index;
  final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      decoration: BoxDecoration(color: c.page, border: Border(top: BorderSide(color: c.line))),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 4),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Pressable(
                    label: items[i].$3, selected: i == index, scale: .93, onTap: () => onTap(i),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: context.motion(Motion.base), curve: Motion.curve,
                          width: i == index ? 54 : 36, height: 32,
                          decoration: BoxDecoration(color: i == index ? c.progressSoft : c.progressSoft.withValues(alpha: 0), borderRadius: BorderRadius.circular(18)),
                          child: AnimatedSwitcher(duration: context.motion(Motion.quick), child: Icon(i == index ? items[i].$2 : items[i].$1, key: ValueKey(i == index), size: 23, color: i == index ? c.progress : c.inkSoft)),
                        ),
                        const SizedBox(height: 3),
                        Text(items[i].$3, maxLines: 1, overflow: TextOverflow.fade, softWrap: false, textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15), style: context.t.labelSmall!.copyWith(fontSize: 12, height: 1.35, color: i == index ? c.progress : c.inkSoft, fontWeight: i == index ? FontWeight.w700 : FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
