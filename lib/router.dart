import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'data/daily.dart';
import 'data/quran.dart';
import 'data/settings.dart';
import 'design/tokens.dart';
import 'domain/srs.dart';
import 'domain/tajweed/tajweed.dart';
import 'features/academy/academy_screen.dart';
import 'features/adhkar/adhkar_screen.dart';
import 'features/dev/dev_screen.dart';
import 'features/dev/gallery.dart';
import 'features/garden/garden_screen.dart';
import 'features/garden/stats_screen.dart';
import 'features/home/home_screen.dart';
import 'features/learn/learn_screen.dart';
import 'features/learn/surah_screen.dart';
import 'features/lesson/lesson_screen.dart';
import 'features/more/about_screen.dart';
import 'features/more/more_screen.dart';
import 'features/more/settings_screen.dart';
import 'features/more/sources_screen.dart';
import 'features/not_found.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/placement/placement_screen.dart';
import 'features/prayer/place.dart';
import 'features/prayer/prayer_screen.dart';
import 'features/prayer/prayer_settings.dart';
import 'features/prayer/qibla_screen.dart';
import 'features/reader/read_tab.dart';
import 'features/reader/reader_screen.dart';
import 'features/reminders/reminders_screen.dart';
import 'features/report/report_screen.dart';
import 'domain/report.dart';
import 'features/review/review_screen.dart';
import 'features/shell.dart';
import 'features/tasbih/tasbih_screen.dart';
import 'features/understand/surah_intro.dart';

final rootKey = GlobalKey<NavigatorState>();

/// Rises gently over the page below. Used for focused work such as a lesson.
Page<void> risePage(GoRouterState s, Widget child) => CustomTransitionPage(
  key: s.pageKey, child: child, transitionDuration: Motion.slow, reverseTransitionDuration: Motion.base,
  transitionsBuilder: (context, a, _, child) {
    final c = CurvedAnimation(parent: a, curve: Motion.curve, reverseCurve: Curves.easeInCubic);
    return FadeTransition(opacity: c, child: context.reduceMotion ? child : SlideTransition(position: Tween(begin: const Offset(0, .05), end: Offset.zero).animate(c), child: child));
  },
);

final routerProvider = Provider<GoRouter>((ref) {
  final q = ref.read(quranProvider);
  int n(GoRouterState s, String k) => int.tryParse(s.pathParameters[k] ?? '') ?? 0;
  Widget ayah(GoRouterState s, Widget Function(AyahRef r) f) {
    final su = n(s, 's'), a = n(s, 'a');
    return q.isValid(su, a) ? f((surah: su, ayah: a)) : const NotFoundScreen();
  }

  Widget surah(GoRouterState s, Widget Function(int s) f) {
    final x = n(s, 's'), unit = s.uri.queryParameters['unit'];
    if (x < 1 || x > 114) return const NotFoundScreen();
    if (unit != null && !ref.read(quranProvider).surah(x).units.any((u) => u.id == unit)) return const NotFoundScreen();
    return f(x);
  }

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: '/home',
    errorBuilder: (_, _) => const NotFoundScreen(),
    redirect: (_, s) => !ref.read(settingsProvider)(Prefs.onboarded) && s.matchedLocation != '/welcome' ? '/welcome' : null,
    routes: [
      StatefulShellRoute(
        builder: (_, _, shell) => shell,
        navigatorContainerBuilder: (_, shell, children) => ShellScreen(shell: shell, children: children),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (_, _) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/learn', builder: (_, _) => const LearnScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/read', builder: (_, _) => const ReadTab())]),
          StatefulShellBranch(routes: [GoRoute(path: '/garden', builder: (_, _) => const GardenScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/more', builder: (_, _) => const MoreScreen())]),
        ],
      ),
      GoRoute(path: '/surah/:s', builder: (_, s) => surah(s, (x) => SurahScreen(surah: x, unit: s.uri.queryParameters['unit']))),
      GoRoute(path: '/lesson/:s/:a', pageBuilder: (_, s) => risePage(s, ayah(s, (r) => LessonScreen(key: ValueKey(r), r: r)))),
      GoRoute(path: '/review', pageBuilder: (_, s) => risePage(s, const ReviewScreen())),
      GoRoute(path: '/known/:s', pageBuilder: (_, s) => risePage(s, surah(s, (x) => PlacementScreen(surah: x, unit: s.uri.queryParameters['unit'])))),
      GoRoute(path: '/reader/:s/:a', builder: (_, s) => ayah(s, (r) => ReaderScreen(start: r))),
      GoRoute(path: '/intro/:s', builder: (_, s) => surah(s, (x) => SurahIntroScreen(surah: x))),
      GoRoute(path: '/search', builder: (_, _) => const SearchScreen()),
      GoRoute(path: '/garden/:s', builder: (_, s) => surah(s, (x) => TreeScreen(surah: x))),
      GoRoute(path: '/stats', builder: (_, _) => const StatsScreen()),
      GoRoute(path: '/academy', builder: (_, _) => const AcademyScreen()),
      GoRoute(path: '/academy/:c', builder: (_, s) => switch (TajweedCategory.values.asNameMap()[s.pathParameters['c']]) { final c? => CategoryScreen(category: c), _ => const NotFoundScreen() }),
      GoRoute(path: '/welcome', builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: '/prayer/place', builder: (_, _) => const PlaceScreen()),
      GoRoute(path: '/prayer', builder: (_, _) => const PrayerScreen()),
      GoRoute(path: '/prayer/month', builder: (_, _) => const MonthScreen()),
      GoRoute(path: '/prayer/settings', builder: (_, _) => const PrayerSettingsScreen()),
      GoRoute(path: '/qibla', builder: (_, _) => const QiblaScreen()),
      GoRoute(path: '/tasbih', pageBuilder: (_, s) => risePage(s, const TasbihScreen())),
      GoRoute(path: '/adhkar', builder: (_, _) => const AdhkarScreen()),
      GoRoute(path: '/adhkar/:c', builder: (_, s) => switch (s.pathParameters['c']!) { final c when c == 'favourites' || duaCategories.contains(c) => AdhkarListScreen(category: c), _ => const NotFoundScreen() }),
      GoRoute(path: '/reminders', builder: (_, _) => const RemindersScreen()),
      GoRoute(path: '/reminders/test', builder: (_, _) => const ReminderTestScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/report', builder: (_, s) {
        final p = s.uri.queryParameters, n = int.tryParse(p['s'] ?? ''), a = int.tryParse(p['a'] ?? '');
        final ok = n != null && a != null && ref.read(quranProvider).isValid(n, a);
        return ReportScreen(ayah: ok ? (surah: n, ayah: a) : null, field: ReportField.values.asNameMap()[p['field']], part: p['part'], work: p['work'], sum: p['sum']);
      }),
      GoRoute(path: '/about', builder: (_, _) => const AboutScreen()),
      GoRoute(path: '/sources', builder: (_, _) => const SourcesScreen()),
      GoRoute(path: '/dev', builder: (_, _) => const DevScreen()),
      GoRoute(path: '/dev/gallery', builder: (_, _) => const GalleryScreen()),
    ],
  );
});
