import 'dart:ui' as ui;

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

  /// true for the Apple Liquid Glass look (clear glass cards and a floating glass tab bar over a soft colourful backdrop)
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
  });

  static Palette of(BuildContext c) => Theme.of(c).extension<Palette>()!;

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(ThemeExtension<Palette>? other, double t) => other is Palette && t > .5 ? other : this;
}

/// Coral accent (tint) of the Liquid Glass look.
const kGlassAccent = Color(0xFFE2553A);

ThemeData buildTheme(Brightness b, String accentId, {bool glass = false, bool apple = false}) {
  if (glass) b = Brightness.light;
  if (glass) apple = false;
  final dark = b == Brightness.dark;
  final tones = kAccents[accentId] ?? kAccents['emerald']!;
  // Apple: iOS system blue tint (systemBlue), like built-in iPhone apps
  final accent = glass ? kGlassAccent : apple ? (dark ? const Color(0xFF0A84FF) : const Color(0xFF007AFF)) : (dark ? tones.$2 : tones.$1);
  final p = apple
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
      // Liquid Glass: clear (not milky) glass, iOS label colours, coral tint
      ? const Palette(
          glass: true,
          bg: Color(0xFFF3EEF3),
          card: Color(0xA6FFFFFF),
          card2: Color(0x73FFFFFF),
          line: Color(0x1A3C3C43),
          fg: Color(0xFF1C1C1E),
          muted: Color(0xFF6C6870),
          accent: kGlassAccent,
          accentInk: Colors.white,
          pos: Color(0xFF1E9A57),
          neg: Color(0xFFD9342B),
          warn: Color(0xFFC06A00),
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
  final scheme = ColorScheme.fromSeed(seedColor: accent, brightness: b).copyWith(
    primary: accent,
    onPrimary: p.accentInk,
    surface: p.card,
    onSurface: p.fg,
    error: p.neg,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme, brightness: b);
  const sheet = Color(0xFFF8F5F8); // Liquid Glass sheets / dialogs: near-clear light glass
  if (apple) return _appleTheme(base, p, dark);
  return base.copyWith(
    scaffoldBackgroundColor: glass ? Colors.transparent : p.bg,
    canvasColor: glass ? sheet : null,
    dialogTheme: glass ? DialogThemeData(backgroundColor: sheet, surfaceTintColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))) : null,
    popupMenuTheme: glass ? PopupMenuThemeData(color: sheet, surfaceTintColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22))) : null,
    segmentedButtonTheme: glass
        ? SegmentedButtonThemeData(
            style: SegmentedButton.styleFrom(
              backgroundColor: const Color(0x40FFFFFF),
              foregroundColor: p.fg,
              selectedBackgroundColor: const Color(0xE6FFFFFF),
              selectedForegroundColor: p.fg,
              side: const BorderSide(color: Color(0xB3FFFFFF)),
            ),
          )
        : null,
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(glass ? 34 : 28))),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: glass ? const Color(0xEB1C1C1E) : (dark ? const Color(0xFF1E2023) : const Color(0xFF15191E)),
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: ZoomPageTransitionsBuilder(),
    }),
  );
}


/// Liquid Glass backdrop behind every page: a soft, colourful light wallpaper (coral, peach, lilac, sky)
/// so the clear glass on top picks up colour like iOS 26.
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
          colors: [Color(0xFFF9ECEB), Color(0xFFF1EDF8), Color(0xFFE9F1F8), Color(0xFFF6E9E1)],
          stops: [0, .38, .7, 1],
        ),
      ),
      child: Stack(children: [
        const Positioned(top: -130, right: -100, child: _Blob(size: 360, color: Color(0x66FF8F73))),
        const Positioned(top: 210, left: -150, child: _Blob(size: 360, color: Color(0x4DAE9CF2))),
        const Positioned(bottom: -150, right: -90, child: _Blob(size: 380, color: Color(0x4D7FC4F0))),
        const Positioned(bottom: 40, left: -110, child: _Blob(size: 300, color: Color(0x40FFC58F))),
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

/// Liquid Glass fill: clear glass with a light diagonal sheen (more see-through in the middle).
const kLiquidFill = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0x99FFFFFF), Color(0x4DFFFFFF), Color(0x66FFFFFF)],
  stops: [0, .55, 1],
);

/// Liquid Glass shadow: wide and soft, plus a hairline contact shadow so the glass sits on the page.
const kLiquidShadow = [
  BoxShadow(color: Color(0x1F2A1F3D), blurRadius: 30, offset: Offset(0, 14), spreadRadius: -14),
  BoxShadow(color: Color(0x0F000000), blurRadius: 2, offset: Offset(0, 1)),
];

/// Specular rim of Liquid Glass: light catches the top-left and bottom-right edges, the sides stay faint,
/// and a soft darker inner edge at the bottom gives the glass thickness. Drawn above the content's edge.
class LiquidRimPainter extends CustomPainter {
  const LiquidRimPainter(this.radius, {this.strength = 1});
  final double radius, strength;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final outer = RRect.fromRectAndRadius(rect.deflate(.6), Radius.circular((radius - .6).clamp(0, 999).toDouble()));
    canvas.drawRRect(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(_o(.95 * strength)),
            Colors.white.withOpacity(_o(.22 * strength)),
            Colors.white.withOpacity(_o(.08 * strength)),
            Colors.white.withOpacity(_o(.65 * strength)),
          ],
          stops: const [0, .3, .62, 1],
        ).createShader(rect),
    );
    final inner = RRect.fromRectAndRadius(rect.deflate(1.8), Radius.circular((radius - 1.8).clamp(0, 999).toDouble()));
    canvas.drawRRect(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withOpacity(.0), Colors.black.withOpacity(_o(.045 * strength))],
          stops: const [.6, 1],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(LiquidRimPainter o) => o.radius != radius || o.strength != strength;
}

double _o(double v) => v.clamp(0.0, 1.0).toDouble();

/// Top highlight inside Liquid Glass (the bright band where light enters the glass). Drawn behind the content.
class LiquidSheenPainter extends CustomPainter {
  const LiquidSheenPainter(this.radius);
  final double radius;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final h = (size.height * .5).clamp(0, 90).toDouble();
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withOpacity(.38), Colors.white.withOpacity(0)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, h)),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(LiquidSheenPainter o) => o.radius != radius;
}

ui.ColorFilter _saturate(double s) {
  const r = .2126, g = .7152, b = .0722;
  return ui.ColorFilter.matrix(<double>[
    r * (1 - s) + s, g * (1 - s), b * (1 - s), 0, 0,
    r * (1 - s), g * (1 - s) + s, b * (1 - s), 0, 0,
    r * (1 - s), g * (1 - s), b * (1 - s) + s, 0, 0,
    0, 0, 0, 1, 0,
  ]);
}

/// A real Liquid Glass surface for floating controls (tab bar, + button): blurs and boosts the colour of
/// whatever scrolls underneath, then adds the clear fill, top highlight and specular rim.
class LiquidGlass extends StatelessWidget {
  const LiquidGlass({super.key, required this.radius, required this.child, this.tint, this.blur = 16});
  final double radius, blur;
  final Widget child;

  /// optional colour tint (e.g. the coral + button); null = clear glass
  final Gradient? tint;
  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: br, boxShadow: kLiquidShadow),
      child: ClipRRect(
        borderRadius: br,
        child: BackdropFilter(
          filter: ui.ImageFilter.compose(outer: _saturate(1.7), inner: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur)),
          child: DecoratedBox(
            decoration: BoxDecoration(borderRadius: br, gradient: tint ?? kLiquidFill),
            child: CustomPaint(
              painter: LiquidSheenPainter(radius),
              foregroundPainter: LiquidRimPainter(radius),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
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
  final r12 = BorderRadius.circular(12);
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
      titleTextStyle: TextStyle(color: p.fg, fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: -.4),
    ),
    dividerColor: p.line,
    dividerTheme: DividerThemeData(color: p.line, thickness: .5, space: 1),
    iconTheme: IconThemeData(color: p.fg),
    listTileTheme: ListTileThemeData(iconColor: p.accent, textColor: p.fg),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF1C1C1E) : const Color(0xFFE9E9EE),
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
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: -.4),
        splashFactory: NoSplash.splashFactory,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.accent,
        backgroundColor: p.card,
        minimumSize: const Size.fromHeight(50),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
      trackColor: WidgetStateProperty.resolveWith((st) => st.contains(WidgetState.selected) ? (dark ? const Color(0xFF30D158) : const Color(0xFF34C759)) : (dark ? const Color(0xFF39393D) : const Color(0xFFE9E9EA))),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    chipTheme: ChipThemeData(backgroundColor: p.card, side: BorderSide.none, shape: const StadiumBorder(), labelStyle: TextStyle(color: p.fg, fontWeight: FontWeight.w500)),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: dark ? const Color(0xFF1C1C1E) : const Color(0xFFE9E9EE),
        selectedBackgroundColor: p.card,
        selectedForegroundColor: p.fg,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: dark ? const Color(0xFF1C1C1E) : const Color(0xFFF2F2F7),
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: p.muted.withOpacity(.5),
      dragHandleSize: const Size(36, 5),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(14))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: dark ? const Color(0xFF2C2C2E) : const Color(0xFFF7F7F9),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      titleTextStyle: TextStyle(color: p.fg, fontSize: 17, fontWeight: FontWeight.w600, letterSpacing: -.4),
    ),
    popupMenuTheme: PopupMenuThemeData(color: dark ? const Color(0xFF2C2C2E) : Colors.white, surfaceTintColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    drawerTheme: DrawerThemeData(backgroundColor: p.bg, surfaceTintColor: Colors.transparent),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: dark ? const Color(0xF22C2C2E) : const Color(0xF21C1C1E),
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 15, letterSpacing: -.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
