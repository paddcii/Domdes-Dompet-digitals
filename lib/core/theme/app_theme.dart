import 'package:flutter/material.dart';

/// Tema Domde: ungu #9B30FF, hijau limau #D4F23B, biru langit #38BDF8,
/// oranye #F97316 untuk tautan/ikon aksen, dan mint #C6F1EC untuk header profil.
class AppTheme {
  static const purple = Color(0xFF9B30FF);
  static const lime = Color(0xFFD4F23B);
  static const cyan = Color(0xFF38BDF8);
  static const orange = Color(0xFFF97316);
  static const pink = Color(0xFFFF6FB5);
  static const mint = Color(0xFFC6F1EC);
  static const ink = Color(0xFF111827);
  static const grey = Color(0xFF6B7280);
  static const line = Color(0xFFE5E7EB);
  static const bg = Color(0xFFF4F4F6);

  static const purpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFA855FF), purple, Color(0xFF8A24F0)],
  );

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final isDark = b == Brightness.dark;
    final base = ColorScheme.fromSeed(seedColor: purple, brightness: b);

    final scheme = isDark
        ? base.copyWith(
            primary: const Color(0xFFB66BFF),
            onPrimary: Colors.white,
            primaryContainer: const Color(0xFF3B1666),
            onPrimaryContainer: Colors.white,
            secondary: lime,
            onSecondary: ink,
            secondaryContainer: lime,
            onSecondaryContainer: ink,
            tertiary: const Color(0xFFFF9A55),
            tertiaryContainer: const Color(0xFF3B2412),
            onTertiaryContainer: const Color(0xFFFFE2C8),
            surface: const Color(0xFF0F0B18),
            onSurface: const Color(0xFFF3EFFA),
            onSurfaceVariant: const Color(0xFFB4ACC2),
            surfaceContainerLowest: const Color(0xFF0A0711),
            surfaceContainerLow: const Color(0xFF151020),
            surfaceContainer: const Color(0xFF1B1428),
            surfaceContainerHigh: const Color(0xFF231A33),
            surfaceContainerHighest: const Color(0xFF2C2140),
            outline: const Color(0xFF6E6382),
            outlineVariant: const Color(0xFF3A2F4F),
            surfaceTint: Colors.transparent,
          )
        : base.copyWith(
            primary: purple,
            onPrimary: Colors.white,
            primaryContainer: const Color(0xFFF1E4FF),
            onPrimaryContainer: ink,
            secondary: lime,
            onSecondary: ink,
            secondaryContainer: lime,
            onSecondaryContainer: ink,
            tertiary: orange,
            tertiaryContainer: const Color(0xFFFFEBD6),
            onTertiaryContainer: const Color(0xFF5A2A00),
            surface: Colors.white,
            onSurface: ink,
            onSurfaceVariant: grey,
            surfaceContainerLowest: Colors.white,
            surfaceContainerLow: const Color(0xFFFAFAFB),
            surfaceContainer: bg,
            surfaceContainerHigh: const Color(0xFFEDEDF0),
            surfaceContainerHighest: line,
            outline: const Color(0xFFD1D5DB),
            outlineVariant: line,
            surfaceTint: Colors.transparent,
          );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  /// Warna pemasukan/pengeluaran yang menyesuaikan mode siang/malam.
  static Color incomeOf(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? const Color(0xFF4ADE9B) : const Color(0xFF16A34A);

  static Color expenseOf(BuildContext c) =>
      Theme.of(c).brightness == Brightness.dark ? const Color(0xFFFF7A8A) : const Color(0xFFE5484D);
}
