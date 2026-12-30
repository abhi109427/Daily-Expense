import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../data/ledger.dart';

abstract final class Space {
  static const double xs = 4,
      sm = 8,
      md = 12,
      lg = 16,
      page = 20,
      section = 24,
      xl = 32;
  static const gap = SizedBox(height: lg),
      small = SizedBox(height: sm),
      block = SizedBox(height: section);
}

abstract final class Corners {
  static final icon = BorderRadius.circular(12),
      field = BorderRadius.circular(14),
      card = BorderRadius.circular(18),
      hero = BorderRadius.circular(22);
}

abstract final class Elevation {
  static const floating = [
    BoxShadow(color: Color(0x21005E56), blurRadius: 14, offset: Offset(0, 5)),
  ];
}

abstract final class Type {
  static const title = TextStyle(
    fontFamily: 'Inter',
    fontSize: 26,
    height: 1.24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.9,
  );
  static const section = TextStyle(
    fontFamily: 'Inter',
    fontSize: 17,
    height: 1.35,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.45,
  );
  static const body = TextStyle(
    fontFamily: 'Inter',
    fontSize: 15,
    height: 1.4,
    fontWeight: FontWeight.w500,
    letterSpacing: -.22,
  );
  static const label = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    height: 1.38,
    fontWeight: FontWeight.w600,
    letterSpacing: -.18,
  );
  static const small = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    height: 1.42,
    fontWeight: FontWeight.w500,
    letterSpacing: -.08,
  );
  static const number = TextStyle(
    fontFamily: 'Inter',
    fontSize: 30,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.0,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static TextStyle amount(double size) =>
      number.copyWith(fontSize: size, letterSpacing: -size * .03);
}

class Palette {
  final bool dark;
  const Palette(this.dark);
  Color get canvas => dark ? const Color(0xff101617) : const Color(0xffF6F8F9);
  Color get card => dark ? const Color(0xff1A2224) : Colors.white;
  Color get ink => dark ? const Color(0xffF3F7F7) : const Color(0xff162329);
  Color get muted => dark ? const Color(0xffA3B2B7) : const Color(0xff607079);
  Color get line => dark ? const Color(0xff303C3F) : const Color(0xffE4E9EB);
  Color get accent => dark ? const Color(0xff69E0CA) : const Color(0xff006D64);
  Color get onAccent => dark ? const Color(0xff00352F) : Colors.white;
  Color get expense => dark ? const Color(0xffFF9990) : const Color(0xffBF483E);
  Color get pay => dark ? const Color(0xffF8BB6E) : const Color(0xffA3590D);
  Color get receive => dark ? const Color(0xff6CDBB0) : const Color(0xff087653);
  Color get hero => dark ? const Color(0xff073F40) : const Color(0xff075452);
  Color get mint => const Color(0xff86EFCE);
  Color tint(Color c) =>
      Color.alphaBlend(c.withValues(alpha: dark ? 0.16 : .09), card);
  Color forKind(Kind k) => switch (k) {
    Kind.expense => expense,
    Kind.pay => pay,
    Kind.receive => receive,
  };
  Color category(Category cat) {
    const light = [
      0xffB66522,
      0xff326ABB,
      0xff007D88,
      0xff7657C2,
      0xffBC4966,
      0xff99539D,
      0xff4D6990,
      0xffB54A39,
      0xff536C71,
    ];
    return Color.lerp(Color(light[cat.index]), Colors.white, dark ? 0.45 : 0)!;
  }
}

extension Style on BuildContext {
  Palette get colors => Palette(Theme.of(this).brightness == Brightness.dark);
  TextStyle get caption => Type.small.copyWith(color: colors.muted);
  double get width => MediaQuery.sizeOf(this).width;
  double get scale => MediaQuery.textScalerOf(this).scale(14) / 14;
  bool get compact => width / scale < 360;
  double get pad => width < 360 ? 14 : Space.page;
}

extension Glyph on Kind {
  IconData get icon => switch (this) {
    Kind.expense => LucideIcons.receiptText,
    Kind.pay => LucideIcons.arrowUpRight,
    Kind.receive => LucideIcons.arrowDownLeft,
  };
}

extension CategoryGlyph on Category {
  IconData get icon => const [
    LucideIcons.utensils,
    LucideIcons.carFront,
    LucideIcons.plane,
    LucideIcons.zap,
    LucideIcons.heartPulse,
    LucideIcons.shoppingBag,
    LucideIcons.graduationCap,
    LucideIcons.popcorn,
    LucideIcons.ellipsis,
  ][index];
}

ThemeData themeFor(bool dark) {
  final p = Palette(dark);
  final brightness = dark ? Brightness.dark : Brightness.light;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: p.accent,
        brightness: brightness,
      ).copyWith(
        primary: p.accent,
        onPrimary: p.onAccent,
        primaryContainer: p.tint(p.accent),
        onPrimaryContainer: p.accent,
        surface: p.card,
        onSurface: p.ink,
        onSurfaceVariant: p.muted,
        surfaceContainerLow: p.canvas,
        surfaceContainerHighest: p.line,
        outlineVariant: p.line,
        outline: p.muted,
        error: p.expense,
      );
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: Corners.field,
    borderSide: BorderSide(color: c, width: w),
  );
  final buttons = ButtonStyle(
    textStyle: const WidgetStatePropertyAll(Type.label),
    minimumSize: const WidgetStatePropertyAll(Size(48, 52)),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: Corners.field),
    ),
  );
  final base = ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: p.canvas,
    splashFactory: InkRipple.splashFactory,
    dividerColor: p.line,
    dividerTheme: DividerThemeData(color: p.line, space: 1, thickness: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: p.canvas,
      foregroundColor: p.ink,
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: Type.section.copyWith(color: p.ink, fontFamily: 'Inter'),
    ),
    filledButtonTheme: FilledButtonThemeData(style: buttons),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: buttons.copyWith(
        side: WidgetStatePropertyAll(BorderSide(color: p.line)),
      ),
    ),
    textButtonTheme: const TextButtonThemeData(
      style: ButtonStyle(textStyle: WidgetStatePropertyAll(Type.label)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: Corners.field),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: Type.body.copyWith(
        color: p.muted,
        fontWeight: FontWeight.w400,
      ),
      errorMaxLines: 3,
      border: border(p.line),
      enabledBorder: border(p.line),
      focusedBorder: border(p.accent, 1.6),
      errorBorder: border(p.expense),
      focusedErrorBorder: border(p.expense, 1.6),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.canvas,
      showDragHandle: true,
      dragHandleColor: p.line,
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: p.ink, displayColor: p.ink),
  );
}
