import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

@immutable
class BayanColors extends ThemeExtension<BayanColors> {
  const BayanColors({
    required this.page, required this.card, required this.raised, required this.line, required this.ink, required this.inkSoft,
    required this.primary, required this.onPrimary, required this.progress, required this.progressSoft, required this.gold,
    required this.goldInk, required this.goldSoft, required this.clay, required this.claySoft, required this.highlight,
  });
  final Color page, card, raised, line, ink, inkSoft, primary, onPrimary, progress, progressSoft, gold, goldInk, goldSoft, clay, claySoft, highlight;

  static const light = BayanColors(
    page: Color(0xFFFDFCF8), card: Color(0xFFF6F2E8), raised: Color(0xFFFFFFFF), line: Color(0xFFE6DFCF),
    ink: Color(0xFF193326), inkSoft: Color(0xFF56685D), primary: Color(0xFF193326), onPrimary: Color(0xFFFDFCF8),
    progress: Color(0xFF237350), progressSoft: Color(0xFFDDEBE1), gold: Color(0xFFD49B24), goldInk: Color(0xFF845606),
    goldSoft: Color(0xFFFAEFD2), clay: Color(0xFFA84A32), claySoft: Color(0xFFF8E3DB), highlight: Color(0xFFF7E3AE),
  );
  static const dark = BayanColors(
    page: Color(0xFF0F1B14), card: Color(0xFF172A1F), raised: Color(0xFF1D3426), line: Color(0xFF2F4A39),
    ink: Color(0xFFF5EFDC), inkSoft: Color(0xFFBDB7A0), primary: Color(0xFF8FCBA5), onPrimary: Color(0xFF0F1B14),
    progress: Color(0xFF5DB585), progressSoft: Color(0xFF21402F), gold: Color(0xFFE5B54A), goldInk: Color(0xFFF0CC78),
    goldSoft: Color(0xFF3A3318), clay: Color(0xFFE58B72), claySoft: Color(0xFF42281F), highlight: Color(0xFF4A4420),
  );

  /// Reading themes of the read mode.
  static const sepia = BayanColors(
    page: Color(0xFFF5EAD3), card: Color(0xFFECDFC3), raised: Color(0xFFFBF3E2), line: Color(0xFFDCCBA8),
    ink: Color(0xFF3B2F1C), inkSoft: Color(0xFF6B5B3F), primary: Color(0xFF3B2F1C), onPrimary: Color(0xFFFBF3E2),
    progress: Color(0xFF3F6B4C), progressSoft: Color(0xFFDDDDBE), gold: Color(0xFFB57C14), goldInk: Color(0xFF7A4F05),
    goldSoft: Color(0xFFF3DFAE), clay: Color(0xFF9C4128), claySoft: Color(0xFFF0D3C2), highlight: Color(0xFFEBCF8A),
  );

  @override
  BayanColors copyWith() => this;

  @override
  BayanColors lerp(BayanColors? o, double t) {
    if (o == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return BayanColors(
      page: l(page, o.page), card: l(card, o.card), raised: l(raised, o.raised), line: l(line, o.line), ink: l(ink, o.ink),
      inkSoft: l(inkSoft, o.inkSoft), primary: l(primary, o.primary), onPrimary: l(onPrimary, o.onPrimary),
      progress: l(progress, o.progress), progressSoft: l(progressSoft, o.progressSoft), gold: l(gold, o.gold),
      goldInk: l(goldInk, o.goldInk), goldSoft: l(goldSoft, o.goldSoft), clay: l(clay, o.clay),
      claySoft: l(claySoft, o.claySoft), highlight: l(highlight, o.highlight),
    );
  }
}

abstract final class Motion {
  static const press = Duration(milliseconds: 90);
  static const quick = Duration(milliseconds: 160);
  static const base = Duration(milliseconds: 280);
  static const slow = Duration(milliseconds: 520);
  static const curve = Curves.easeOutCubic;
  static final tile = SpringDescription(mass: 1, stiffness: 420, damping: 30);
}

abstract final class Gap {
  static const margin = 20.0;
  static const tile = 14.0;
  static const card = 20.0;
  static const sheet = 28.0;
}

const verseSizes = [26.0, 30.0, 36.0, 42.0];

extension BayanContext on BuildContext {
  BayanColors get c => Theme.of(this).extension<BayanColors>()!;
  TextTheme get t => Theme.of(this).textTheme;
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';

  /// Movement time, or a short fade when motion is reduced.
  Duration motion(Duration d) => reduceMotion ? const Duration(milliseconds: 120) : d;
}

ThemeData buildTheme(BayanColors c, Brightness b, {required bool arabic}) {
  final family = arabic ? 'IBM Plex Sans Arabic' : 'Plus Jakarta Sans';
  final fallback = arabic ? const ['Plus Jakarta Sans'] : const ['IBM Plex Sans Arabic'];
  TextStyle s(double size, double h, FontWeight w, {Color? color, double? sp}) => TextStyle(
    fontFamily: family, fontFamilyFallback: fallback, fontSize: size, height: arabic ? 1.55 : h / size,
    fontWeight: w, color: color ?? c.ink, letterSpacing: arabic ? 0 : (sp ?? 0), leadingDistribution: TextLeadingDistribution.even,
  );
  final bold = arabic ? FontWeight.w700 : FontWeight.w700;
  final text = TextTheme(
    displayMedium: s(32, 38, bold, sp: -0.6), titleLarge: s(22, 28, bold, sp: -0.3), titleMedium: s(17, 24, bold, sp: -0.1),
    bodyLarge: s(16, 24, FontWeight.w400), bodyMedium: s(16, 24, FontWeight.w400), labelLarge: s(14, 20, FontWeight.w500),
    bodySmall: s(13, 18, FontWeight.w500, color: c.inkSoft), labelSmall: s(13, 18, FontWeight.w500, color: c.inkSoft),
  );
  return ThemeData(
    useMaterial3: true, brightness: b, scaffoldBackgroundColor: c.page, canvasColor: c.page, fontFamily: family,
    fontFamilyFallback: fallback, textTheme: text, extensions: [c], splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent, dividerColor: c.line,
    colorScheme: ColorScheme.fromSeed(seedColor: c.progress, brightness: b).copyWith(
      primary: c.primary, onPrimary: c.onPrimary, surface: c.page, onSurface: c.ink, error: c.clay, secondary: c.progress,
    ),
    textSelectionTheme: TextSelectionThemeData(cursorColor: c.progress, selectionHandleColor: c.progress, selectionColor: c.progress.withValues(alpha: .25)),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
    }),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: c.card, hintStyle: text.bodyMedium!.copyWith(color: c.inkSoft),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c.progress, width: 2)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.onPrimary : c.inkSoft),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.progress : c.card),
      trackOutlineColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.progress : c.line),
    ),
    sliderTheme: SliderThemeData(activeTrackColor: c.progress, inactiveTrackColor: c.line, thumbColor: c.progress, overlayColor: c.progress.withValues(alpha: .12), trackHeight: 4),
  );
}
