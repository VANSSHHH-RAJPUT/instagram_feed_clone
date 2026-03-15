import 'package:flutter/material.dart';

class AppTheme {
  // ── Brand colors ───────────────────────────────────────────────────────────
  static const gradientStart = Color(0xFF833AB4);
  static const gradientMid = Color(0xFFE1306C);
  static const gradientEnd = Color(0xFFF77737);

  static const igGradient = LinearGradient(
    colors: [gradientStart, gradientMid, gradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ── Light palette ──────────────────────────────────────────────────────────
  static const _lightBg = Color(0xFFF2F2F7);
  static const _lightCard = Color(0xFFFFFFFF);
  static const _lightText = Color(0xFF0A0A0F);
  static const _lightSubtext = Color(0xFF6B7280);
  static const _lightBorder = Color(0xFFE5E7EB);
  static const _lightGlass = Color(0x99FFFFFF);
  static const _lightGlassBorder = Color(0x55FFFFFF);

  // ── Dark palette ───────────────────────────────────────────────────────────
  static const _darkBg = Color(0xFF0A0A0F);
  static const _darkCard = Color(0xFF141420);
  static const _darkText = Color(0xFFF0F0F8);
  static const _darkSubtext = Color(0xFF9CA3AF);
  static const _darkBorder = Color(0xFF1E1E2E);
  static const _darkGlass = Color(0x22FFFFFF);
  static const _darkGlassBorder = Color(0x33FFFFFF);

  // ── Helpers ────────────────────────────────────────────────────────────────
  static bool _isDark(BuildContext ctx) =>
      Theme.of(ctx).brightness == Brightness.dark;

  static Color bg(BuildContext ctx) => _isDark(ctx) ? _darkBg : _lightBg;
  static Color card(BuildContext ctx) => _isDark(ctx) ? _darkCard : _lightCard;
  static Color text(BuildContext ctx) => _isDark(ctx) ? _darkText : _lightText;
  static Color subtext(BuildContext ctx) =>
      _isDark(ctx) ? _darkSubtext : _lightSubtext;
  static Color border(BuildContext ctx) =>
      _isDark(ctx) ? _darkBorder : _lightBorder;
  static Color glass(BuildContext ctx) =>
      _isDark(ctx) ? _darkGlass : _lightGlass;
  static Color glassBorder(BuildContext ctx) =>
      _isDark(ctx) ? _darkGlassBorder : _lightGlassBorder;

  // ── ThemeData ──────────────────────────────────────────────────────────────
  static ThemeData light() => ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: _lightBg,
        colorScheme: const ColorScheme.light(primary: gradientMid),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: _lightText,
        ),
        fontFamily: 'Roboto',
        useMaterial3: false,
      );

  static ThemeData dark() => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _darkBg,
        colorScheme: const ColorScheme.dark(primary: gradientMid),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: _darkText,
        ),
        fontFamily: 'Roboto',
        useMaterial3: false,
      );
}
