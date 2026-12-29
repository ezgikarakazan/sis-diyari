import 'package:material_ui/material_ui.dart';

abstract final class Palette {
  static const night = Color(0xFF14323A);
  static const deep = Color(0xFF0D242B);
  static const fog = Color(0xFF8FA9AC);
  static const paper = Color(0xFFF6EFDC);
  static const ink = Color(0xFF1B2F35);
  static const lamp = Color(0xFFFFC145);
  static const meadow = Color(0xFF4F9A6B);
  static const brick = Color(0xFFC4553B);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: Palette.night,
    brightness: Brightness.dark,
    primary: Palette.lamp,
    onPrimary: Palette.ink,
    surface: Palette.night,
    onSurface: Palette.paper,
  );
  return ThemeData(
    colorScheme: scheme,
    fontFamily: 'Baloo2',
    fontFamilyFallback: const ['Signs'],
    scaffoldBackgroundColor: Palette.night,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        textStyle: const TextStyle(
          fontFamily: 'Baloo2',
          fontFamilyFallback: ['Signs'],
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}
