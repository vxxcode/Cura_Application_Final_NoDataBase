import 'package:material_ui/material_ui.dart';

import 'transitions.dart';

class Cura {
  static const teal = Color(0xFF2F6B4C); // primary forest green
  static const tealDark = Color(0xFF214D37);
  static const sage = Color(0xFF5B9A74); // soft accent for headlines
  static const yellow = Color(0xFFDCE5A3); // lime highlight
  static const mint = Color(0xFFF8F7F1); // page background
  static const ink = Color(0xFF1D2B24); // main text on light
}

const _serifFallback = ['Georgia', 'Noto Serif', 'serif'];

/// Display style used for headlines so every screen shares one voice.
TextStyle serif({
  double size = 20,
  FontWeight weight = FontWeight.w800,
  Color? color,
  double? height,
  FontStyle style = FontStyle.normal,
}) =>
    TextStyle(
      fontFamily: 'serif',
      fontFamilyFallback: _serifFallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      fontStyle: style,
    );

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  var scheme = ColorScheme.fromSeed(seedColor: Cura.teal, brightness: b);
  scheme = scheme.copyWith(
    primary: dark ? scheme.primary : Cura.teal,
    secondary: Cura.sage,
  );
  final stadium = RoundedRectangleBorder(borderRadius: BorderRadius.circular(30));
  const pad = EdgeInsets.symmetric(horizontal: 22, vertical: 14);
  const minSize = Size(64, 52);
  final fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(
        color: dark ? Colors.white24 : const Color(0x262F6B4C)),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? null : Cura.mint,
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final p in TargetPlatform.values)
          p: const SmoothPageTransitionsBuilder(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? null : Cura.mint,
      foregroundColor: dark ? null : Cura.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: serif(size: 22, color: dark ? Colors.white : Cura.ink),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: stadium,
        padding: pad,
        minimumSize: minSize,
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: stadium,
        padding: pad,
        minimumSize: minSize,
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0x14FFFFFF) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.primary, width: 1.6),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? null : Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      indicatorColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
            size: 26,
            color: states.contains(WidgetState.selected)
                ? (dark ? scheme.primary : Cura.teal)
                : (dark ? Colors.white70 : Cura.ink),
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w800
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? (dark ? scheme.primary : Cura.teal)
                : (dark ? Colors.white70 : Cura.ink),
          )),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
  );
}
