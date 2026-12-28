import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'data/quran.dart';
import 'data/settings.dart';
import 'design/tokens.dart';
import 'design/verse.dart';
import 'l10n/app_localizations.dart';

/// Themes and languages cross-fade: colours lerp through AnimatedTheme, and a
/// language change fades the whole page.
ThemeMode themeModeOf(String s) => switch (s) { 'dark' => ThemeMode.dark, 'system' => ThemeMode.system, _ => ThemeMode.light };

class BayanShell extends ConsumerWidget {
  const BayanShell({super.key, required this.builder});
  final Widget Function(BuildContext context, ThemeData light, ThemeData dark, ThemeMode mode, Locale? locale, TransitionBuilder wrap) builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final code = ref.pref(Prefs.locale);
    final locale = code.isEmpty ? null : Locale(code);
    final arabic = (locale ?? WidgetsBinding.instance.platformDispatcher.locale).languageCode == 'ar';
    return builder(
      context,
      buildTheme(BayanColors.light, Brightness.light, arabic: arabic),
      buildTheme(BayanColors.dark, Brightness.dark, arabic: arabic),
      themeModeOf(ref.pref(Prefs.theme)),
      locale,
      (context, child) => VerseScope(
        guide: ref.watch(tajweedGuideProvider),
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: Theme.of(context).brightness == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
          // only the new language fades in: two copies of the navigator cannot stand side by side
          child: AnimatedSwitcher(duration: Motion.base, layoutBuilder: (now, _) => now!, child: KeyedSubtree(key: ValueKey(Localizations.localeOf(context).languageCode), child: child!)),
        ),
      ),
    );
  }
}

const localizationDelegates = AppLocalizations.localizationsDelegates;
const supportedLocales = [Locale('en'), Locale('ar')];
