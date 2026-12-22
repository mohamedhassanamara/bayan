import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart' show Geolocator;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/prayer.dart';
import '../../data/settings.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../domain/prayer/times.dart';
import '../../services/location.dart';
import 'methods.dart';

/// Location button and city search. Used in onboarding and in settings.
class PlacePicker extends ConsumerStatefulWidget {
  const PlacePicker({super.key, required this.onPicked});
  final VoidCallback onPicked;
  @override
  ConsumerState<PlacePicker> createState() => _PlaceState();
}

class _PlaceState extends ConsumerState<PlacePicker> {
  final _text = TextEditingController();
  var _busy = false;
  LocateResult? _problem;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _gps() async {
    setState(() => _busy = true);
    final r = await locate(ref);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _problem = r == LocateResult.ok ? null : r;
    });
    if (r == LocateResult.ok) widget.onPicked();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final cities = ref.watch(citiesProvider).value;
    final found = cities == null ? const <City>[] : searchCities(cities, _text.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BayanButton(l.placeUse, icon: Icons.my_location_rounded, kind: ButtonKind.soft, busy: _busy, onTap: _gps),
        AnimatedSize(
          duration: context.motion(Motion.base), curve: Motion.curve,
          child: _problem == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    children: [
                      Semantics(liveRegion: true, child: Text(_problem == LocateResult.denied ? l.placeDenied : l.placeFailed, style: context.t.bodyLarge)),
                      if (_problem == LocateResult.denied) BayanButton(l.placeOpenSettings, kind: ButtonKind.text, dense: true, onTap: Geolocator.openAppSettings),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _text, onChanged: (_) => setState(() {}), textInputAction: TextInputAction.search, autocorrect: false,
          decoration: InputDecoration(hintText: l.placeSearch, prefixIcon: const Icon(Icons.search_rounded)),
        ),
        const SizedBox(height: 6),
        if (_text.text.trim().isNotEmpty && found.isEmpty && cities != null) Padding(padding: const EdgeInsets.all(12), child: Text(l.placeNone, style: context.t.bodyLarge)),
        for (final c in found.take(12))
          Pressable(
            scale: .99,
            onTap: () {
              ref.read(settingsProvider.notifier).putAll(placeValues(c));
              FocusManager.instance.primaryFocus?.unfocus();
              _text.clear();
              widget.onPicked();
            },
            child: Container(
              constraints: const BoxConstraints(minHeight: 52), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), alignment: AlignmentDirectional.centerStart,
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.c.line))),
              child: Row(children: [Expanded(child: Text(c.label(context.isArabic), style: context.t.bodyLarge)), Text(c.country, style: context.t.bodySmall)]),
            ),
          ),
      ],
    );
  }
}

String placeName(WidgetRef ref, bool arabic) {
  final a = ref.pref(Prefs.placeAr);
  return arabic && a.isNotEmpty ? a : ref.pref(Prefs.place);
}

class PlaceScreen extends ConsumerWidget {
  const PlaceScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    return Scaffold(
      appBar: BayanAppBar(title: l.placeTitle),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          Text(l.placeWhy, style: context.t.bodyLarge),
          const SizedBox(height: 18),
          PlacePicker(onPicked: () {
            toast(context, l.placeSet(placeName(ref, context.isArabic)));
            context.canPop() ? context.pop() : context.go('/home');
          }),
        ],
      ),
    );
  }
}

Future<void> showMethodSheet(BuildContext context) => showBayanSheet(
  context,
  title: context.l.calcMethod,
  builder: (_) => Consumer(
    builder: (context, ref, _) {
      final now = ref.pref(Prefs.method);
      return RowGroup(
        children: [
          for (final m in calculationMethods)
            RowItem(
              title: methodName(m, context.isArabic),
              trailing: m == now ? Icon(Icons.check_circle_rounded, color: context.c.progress) : null,
              onTap: () {
                ref.put(Prefs.method, m);
                Navigator.pop(context);
              },
            ),
        ],
      );
    },
  ),
);
