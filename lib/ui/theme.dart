import 'package:flutter/material.dart';

/// Accent colours — same list as the web app (id, label, light tone, dark tone).
const kAccents = <String, (Color, Color)>{
  'emerald': (Color(0xFF1F9D63), Color(0xFF4CC38A)),
  'teal': (Color(0xFF0E8C86), Color(0xFF2EC4B6)),
  'blue': (Color(0xFF2563EB), Color(0xFF5B8DEF)),
  'navy': (Color(0xFF1E3A8A), Color(0xFF7091DD)),
  'indigo': (Color(0xFF4F46E5), Color(0xFF8B85F0)),
  'purple': (Color(0xFF7C3AED), Color(0xFFA78BFA)),
  'rose': (Color(0xFFBE185D), Color(0xFFF27AAE)),
  'amber': (Color(0xFFB45309), Color(0xFFE9B04F)),
  'graphite': (Color(0xFF475569), Color(0xFFA3B1C2)),
};

/// Colours used across the app (true black in dark mode).
class Palette extends ThemeExtension<Palette> {
  final Color bg, card, card2, line, fg, muted, accent, accentInk, pos, neg, warn;

  /// true for the warm frosted-glass look (translucent cards over a soft warm backdrop)
  final bool glass;

  /// true for the Apple (iOS) look: system colours, grouped white cards, iOS bars, swipe-back pages
  final bool apple;
  const Palette({
    this.glass = false,
    this.apple = false,
    required this.bg,
    required this.card,
    required this.card2,
    required this.line,
    required this.fg,
    required this.muted,
    required this.accent,
    required this.accentInk,
    required this.pos,
    required this.neg,
    required this.warn,
    this.sheetC,
    this.fieldC,
    this.switchC,
    this.accent2C,
    this.themed = false,
  });

  /// Apple-style surfaces (popups, text boxes, switches). Null = the iOS system defaults.
  final Color? sheetC, fieldC, switchC, accent2C;

  /// true when one of the colour themes (Carbon Lime, Lavender…) is on
  final bool themed;
  Color get accent2 => accent2C ?? accent;

  static Palette of(BuildContext c) => Theme.of(c).extension<Palette>()!;

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(ThemeExtension<Palette>? other, double t) => other is Palette && t > .5 ? other : this;
}

/// Colour themes for the Apple style (from the palettes in the reference videos).
/// id → (name, dark?, bg, card, card2, fg, muted, accent, accentInk, accent2, pos, neg, warn)
typedef AppTheme = ({String name, bool dark, Color bg, Color card, Color card2, Color fg, Color muted, Color accent, Color ink, Color accent2, Color pos, Color neg, Color warn});
const kThemes = <String, AppTheme>{
  'carbon': (
    name: 'Carbon Lime', dark: true, bg: Color(0xFF0A0C0A), card: Color(0xFF151B17), card2: Color(0xFF1C2420), fg: Color(0xFFF1F5EE), muted: Color(0xFF8C988F),
    accent: Color(0xFFC8FF4D), ink: Color(0xFF0A0C0A), accent2: Color(0xFF2DE2C4), pos: Color(0xFF2DE2C4), neg: Color(0xFFFF6B5E), warn: Color(0xFFFFB23F),
  ),
  'lavender': (
    name: 'Lavender', dark: false, bg: Color(0xFFF2F0FA), card: Color(0xFFFFFFFF), card2: Color(0xFFE8E5F6), fg: Color(0xFF181830), muted: Color(0xFF6D6A88),
    accent: Color(0xFF7B5CFF), ink: Color(0xFFFFFFFF), accent2: Color(0xFFFF7EB3), pos: Color(0xFF1E9A63), neg: Color(0xFFE5484D), warn: Color(0xFFC27400),
  ),
  'violet': (
    name: 'Night Violet', dark: true, bg: Color(0xFF0B0614), card: Color(0xFF170F26), card2: Color(0xFF1E1430), fg: Color(0xFFF4EEFF), muted: Color(0xFF9A8FB5),
    accent: Color(0xFF9D4EFF), ink: Color(0xFFFFFFFF), accent2: Color(0xFFE07FCC), pos: Color(0xFF4CD69B), neg: Color(0xFFFF6B8A), warn: Color(0xFFFFB23F),
  ),
  'oat': (
    name: 'Oat Cream', dark: false, bg: Color(0xFFF3ECE4), card: Color(0xFFFFFBF6), card2: Color(0xFFEADFD2), fg: Color(0xFF2B211C), muted: Color(0xFF8A766A),
    accent: Color(0xFFC0502A), ink: Color(0xFFFFFFFF), accent2: Color(0xFFA47864), pos: Color(0xFF2E8B57), neg: Color(0xFFD03A2C), warn: Color(0xFFB5731B),
  ),
  'amber': (
    name: 'Molten Amber', dark: true, bg: Color(0xFF0C0906), card: Color(0xFF1A140E), card2: Color(0xFF231A12), fg: Color(0xFFFFF4E6), muted: Color(0xFFA8957F),
    accent: Color(0xFFFFB23F), ink: Color(0xFF1A1208), accent2: Color(0xFFFF5A3C), pos: Color(0xFF5BD08F), neg: Color(0xFFFF5A3C), warn: Color(0xFFFFB23F),
  ),
};

/// Coral accent of the glass look.
const kGlassAccent = Color(0xFFE2553A);

ThemeData buildTheme(Brightness b, String accentId, {bool glass = false, bool apple = false, String themeId = 'ios'}) {
  if (glass) b = Brightness.light;
  if (glass) apple = false;
  final th = apple ? kThemes[themeId] : null;
  if (th != null) b = th.dark ? Brightness.dark : Brightness.light; // each colour theme has its own light / dark
  final dark = b == Brightness.dark;
  final tones = kAccents[accentId] ?? kAccents['emerald']!;
  // Apple: iOS system blue tint (systemBlue), like built-in iPhone apps
  final accent = glass ? kGlassAccent : apple ? (dark ? const Color(0xFF0A84FF) : const Color(0xFF007AFF)) : (dark ? tones.$2 : tones.$1);
  final p = th != null
      ? Palette(
          apple: true,
          themed: true,
          bg: th.bg,
          card: th.card,
          card2: th.card2,
          line: th.fg.withOpacity(dark ? .09 : .08),
          fg: th.fg,
          muted: th.muted,
          accent: th.accent,
          accentInk: th.ink,
          pos: th.pos,
          neg: th.neg,
          warn: th.warn,
          accent2C: th.accent2,
          sheetC: dark ? Color.lerp(th.bg, th.card2, .75) : Color.lerp(th.bg, Colors.white, .6),
          fieldC: dark ? th.card2 : Color.lerp(th.card2, th.bg, .3),
          switchC: dark ? th.accent : th.accent,
        )
      : apple
      ? (dark
          // iOS dark: systemBackground black, secondarySystemGrouped #1C1C1E, separator, label colours
          ? Palette(
              apple: true,
              bg: Colors.black,
              card: const Color(0xFF1C1C1E),
              card2: const Color(0xFF2C2C2E),
              line: const Color(0x99545458),
              fg: Colors.white,
              muted: const Color(0xFF8E8E93),
              accent: accent,
              accentInk: Colors.white,
              pos: const Color(0xFF30D158),
              neg: const Color(0xFFFF453A),
              warn: const Color(0xFFFF9F0A),
            )
          // iOS light: systemGroupedBackground #F2F2F7 with white grouped cards
          : Palette(
              apple: true,
              bg: const Color(0xFFF2F2F7),
              card: Colors.white,
              card2: const Color(0xFFF2F2F7),
              line: const Color(0x2E3C3C43),
              fg: Colors.black,
              muted: const Color(0xFF8A8A8E),
              accent: accent,
              accentInk: Colors.white,
              pos: const Color(0xFF248A3D),
              neg: const Color(0xFFFF3B30),
              warn: const Color(0xFFC93400),
            ))
      : glass
      ? const Palette(
          glass: true,
          bg: Color(0xFFF4E6DF),
          card: Color(0xBFFFFFFF),
          card2: Color(0x8CFFFFFF),
          line: Color(0x1F6B3A2C),
          fg: Color(0xFF2A1C18),
          muted: Color(0xFF86675E),
          accent: kGlassAccent,
          accentInk: Colors.white,
          pos: Color(0xFF1E9A60),
          neg: Color(0xFFD23F31),
          warn: Color(0xFFC07300),
        )
      : dark
      ? Palette(
          bg: Colors.black,
          card: const Color(0xFF111214),
          card2: const Color(0xFF1A1B1E),
          line: const Color(0x17FFFFFF),
          fg: const Color(0xFFF2F4F5),
          muted: const Color(0xFF9AA3AB),
          accent: accent,
          accentInk: const Color(0xFF06140D),
          pos: const Color(0xFF4CC38A),
          neg: const Color(0xFFF26B5E),
          warn: const Color(0xFFF2A23C),
        )
      : Palette(
          bg: const Color(0xFFF2F4F6),
          card: Colors.white,
          card2: const Color(0xFFF7F8FA),
          line: const Color(0x14000000),
          fg: const Color(0xFF15191E),
          muted: const Color(0xFF6A747D),
          accent: accent,
          accentInk: Colors.white,
          pos: const Color(0xFF1F9D63),
          neg: const Color(0xFFD9443A),
          warn: const Color(0xFFC77700),
        );
  final scheme = ColorScheme.fromSeed(seedColor: p.accent, brightness: b).copyWith(
    primary: p.accent,
    onPrimary: p.accentInk,
    surface: p.card,
    onSurface: p.fg,
    error: p.neg,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: b);
  const sheet = Color(0xFFFBF2EE);
  if (apple) return _appleTheme(base, p, dark);
  return base.copyWith(
    scaffoldBackgroundColor: glass ? Colors.transparent : p.bg,
    canvasColor: glass ? sheet : null,
    dialogTheme: glass ? const DialogThemeData(backgroundColor: sheet, surfaceTintColor: Colors.transparent) : null,
    popupMenuTheme: glass ? const PopupMenuThemeData(color: sheet, surfaceTintColor: Colors.transparent) : null,
    drawerTheme: glass ? const DrawerThemeData(backgroundColor: sheet, surfaceTintColor: Colors.transparent) : null,
    chipTheme: glass ? ChipThemeData(backgroundColor: p.card2, side: BorderSide(color: Colors.white.withOpacity(.7)), shape: const StadiumBorder()) : null,
    extensions: [p],
    textTheme: base.textTheme.apply(bodyColor: p.fg, displayColor: p.fg),
    appBarTheme: AppBarTheme(
      backgroundColor: glass ? Colors.transparent : p.bg,
      surfaceTintColor: Colors.transparent,
      foregroundColor: p.fg,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(color: p.fg, fontSize: 20, fontWeight: FontWeight.w700),
    ),
    dividerColor: p.line,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.card2,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: p.line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: accent, width: 1.6)),
      labelStyle: TextStyle(color: p.muted),
      hintStyle: TextStyle(color: p.muted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: p.accentInk,
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.fg,
        minimumSize: const Size.fromHeight(54),
        side: BorderSide(color: accent.withOpacity(.6)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: glass ? sheet : (dark ? const Color(0xFF0E0E10) : Colors.white),
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: glass ? const Color(0xFF3A241E) : (dark ? const Color(0xFF1E2023) : const Color(0xFF15191E)),
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: ZoomPageTransitionsBuilder(),
    }),
  );
}


/// Soft warm backdrop behind every page in the glass look (blurred-room feel: warm gradient + glowing blobs).
class GlassBackdrop extends StatelessWidget {
  const GlassBackdrop({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEBD3C7), Color(0xFFF6EAE3), Color(0xFFE6C9BB), Color(0xFFD9B3A2)],
          stops: [0, .35, .7, 1],
        ),
      ),
      child: Stack(children: [
        const Positioned(top: -120, right: -90, child: _Blob(size: 320, color: Color(0x55F08A6C))),
        const Positioned(bottom: 80, left: -120, child: _Blob(size: 340, color: Color(0x40FFFFFF))),
        const Positioned(bottom: -140, right: -60, child: _Blob(size: 300, color: Color(0x40C9785E))),
        Positioned.fill(child: child),
      ]),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});
  final double size;
  final Color color;
  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [color, color.withOpacity(0)])),
        ),
      );
}


/// Apple (iOS) look — follows Apple's Human Interface Guidelines: grouped backgrounds, hairline separators,
/// 17pt semibold centred navigation titles, tight tracking on large text, 12pt-radius controls, iOS switch colours.
ThemeData _appleTheme(ThemeData base, Palette p, bool dark) {
  final t = base.textTheme.apply(bodyColor: p.fg, displayColor: p.fg);
  TextStyle? tight(TextStyle? x, double ls) => x?.copyWith(letterSpacing: ls);
  final text = t.copyWith(
    displayLarge: tight(t.displayLarge, -1.2),
    displayMedium: tight(t.displayMedium, -1),
    displaySmall: tight(t.displaySmall, -.8),
    headlineLarge: tight(t.headlineLarge, -.7),
    headlineMedium: tight(t.headlineMedium, -.6),
    headlineSmall: tight(t.headlineSmall, -.5),
    titleLarge: tight(t.titleLarge, -.4),
    titleMedium: tight(t.titleMedium, -.3),
    bodyLarge: tight(t.bodyLarge, -.2),
    bodyMedium: tight(t.bodyMedium, -.1),
  );
  final r12 = BorderRadius.circular(14);
  // Surfaces: the colour theme's own, else the iOS system colours
  final sheetBg = p.sheetC ?? (dark ? const Color(0xFF1C1C1E) : const Color(0xFFF2F2F7));
  final fieldBg = p.fieldC ?? (dark ? const Color(0xFF1C1C1E) : const Color(0xFFE9E9EE));
  final dialogBg = p.sheetC ?? (dark ? const Color(0xFF2C2C2E) : const Color(0xFFF7F7F9));
  final menuBg = p.sheetC ?? (dark ? const Color(0xFF2C2C2E) : Colors.white);
  final switchOn = p.switchC ?? (dark ? const Color(0xFF30D158) : const Color(0xFF34C759));
  return base.copyWith(
    scaffoldBackgroundColor: p.bg,
    canvasColor: p.bg,
    extensions: [p],
    textTheme: text,
    splashFactory: NoSplash.splashFactory, // iOS highlights instead of Material ripples
    highlightColor: p.fg.withOpacity(.06),
    appBarTheme: AppBarTheme(
      backgroundColor: p.bg,
      surfaceTintColor: Colors.transparent,
      foregroundColor: p.accent,
      iconTheme: IconThemeData(color: p.accent),
      actionsIconTheme: IconThemeData(color: p.accent),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(color: p.fg, fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: -.4),
    ),
    dividerColor: p.line,
    dividerTheme: DividerThemeData(color: p.line, thickness: .5, space: 1),
    iconTheme: IconThemeData(color: p.fg),
    listTileTheme: ListTileThemeData(iconColor: p.accent, textColor: p.fg),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: fieldBg,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(borderRadius: r12, borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: r12, borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(borderRadius: r12, borderSide: BorderSide(color: p.accent, width: 1.4)),
      labelStyle: TextStyle(color: p.muted),
      hintStyle: TextStyle(color: p.muted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.accent,
        foregroundColor: p.accentInk,
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(), // pill buttons, like iOS 26
        elevation: 0,
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: -.4),
        splashFactory: NoSplash.splashFactory,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.accent,
        backgroundColor: p.card,
        minimumSize: const Size.fromHeight(52),
        side: BorderSide(color: p.line),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: -.4),
        splashFactory: NoSplash.splashFactory,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: p.accent, textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: -.3), splashFactory: NoSplash.splashFactory),
    ),
    switchTheme: SwitchThemeData(
      // iOS switch colours: green track when on, white thumb
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith((st) => st.contains(WidgetState.selected) ? switchOn : (p.themed ? p.card2 : (dark ? const Color(0xFF39393D) : const Color(0xFFE9E9EA)))),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    chipTheme: ChipThemeData(backgroundColor: p.card, selectedColor: p.accent.withOpacity(.18), side: BorderSide(color: p.line), shape: const StadiumBorder(), labelStyle: TextStyle(color: p.fg, fontWeight: FontWeight.w600)),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: fieldBg,
        selectedBackgroundColor: p.themed ? p.accent : p.card,
        selectedForegroundColor: p.themed ? p.accentInk : p.fg,
        side: BorderSide.none,
        shape: const StadiumBorder(),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: sheetBg,
      modalBackgroundColor: sheetBg,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: p.muted.withOpacity(.45),
      dragHandleSize: const Size(38, 5),
      modalBarrierColor: Colors.black.withOpacity(dark ? .55 : .28), // dim to focus
      clipBehavior: Clip.antiAlias,
      // big, soft corners like iOS 26 sheets
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: dialogBg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      barrierColor: Colors.black.withOpacity(dark ? .55 : .28),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30), side: BorderSide(color: p.fg.withOpacity(dark ? .08 : .04))),
      titleTextStyle: TextStyle(color: p.fg, fontSize: 19, fontWeight: FontWeight.w700, letterSpacing: -.5),
      contentTextStyle: TextStyle(color: p.fg.withOpacity(.8), fontSize: 15, height: 1.35, letterSpacing: -.2),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: menuBg,
      surfaceTintColor: Colors.transparent,
      elevation: 14,
      shadowColor: Colors.black.withOpacity(dark ? .6 : .18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: p.fg.withOpacity(dark ? .08 : .05))),
      textStyle: TextStyle(color: p.fg, fontSize: 16, letterSpacing: -.3),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(backgroundColor: p.accent, foregroundColor: p.accentInk, elevation: 4, highlightElevation: 2, shape: const StadiumBorder(), extendedPadding: const EdgeInsets.symmetric(horizontal: 22), extendedTextStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: -.3)), // pill: round FABs stay round, "New report" fits
    checkboxTheme: CheckboxThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
    datePickerTheme: DatePickerThemeData(backgroundColor: dialogBg, surfaceTintColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
    timePickerTheme: TimePickerThemeData(backgroundColor: dialogBg, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
    drawerTheme: DrawerThemeData(backgroundColor: p.bg, surfaceTintColor: Colors.transparent, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.horizontal(right: Radius.circular(28)))),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: dark ? Color.lerp(sheetBg, Colors.white, .1)!.withOpacity(.96) : const Color(0xF21C1C1E),
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 15, letterSpacing: -.2),
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}

/// Darker shade of a colour for gradients under white text; bright accents (lime, amber) are taken deeper so white stays readable.
Color deepen(Color c, double t) {
  final l = c.computeLuminance();
  final extra = l > .55 ? .45 : l > .35 ? .25 : 0.0;
  return Color.lerp(c, Colors.black, (t + extra).clamp(0, .85).toDouble())!;
}
