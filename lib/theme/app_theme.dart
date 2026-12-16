import 'package:flutter/material.dart';

class AppColors {
  static const seed = Color(0xFF4F46E5);
  static const gradA = Color(0xFF4F46E5);
  static const gradB = Color(0xFF7C3AED);

  static const palet = [
    Color(0xFF4F46E5),
    Color(0xFF0EA5E9),
    Color(0xFF14B8A6),
    Color(0xFFF59E0B),
    Color(0xFFEC4899),
    Color(0xFF8B5CF6),
  ];

  /// Warna tetap untuk sebuah teks (misalnya nama kelas).
  static Color untuk(String s) {
    var h = 0;
    for (final c in s.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    return palet[h % palet.length];
  }
}

class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final gelap = b == Brightness.dark;
    final skema =
        ColorScheme.fromSeed(seedColor: AppColors.seed, brightness: b);
    final latar = gelap ? const Color(0xFF0F1220) : const Color(0xFFF5F6FB);
    final kartu = gelap ? const Color(0xFF1A1E33) : Colors.white;
    final garis = gelap ? const Color(0xFF2A2F4A) : const Color(0xFFE6E8F2);
    final sudut = BorderRadius.circular(14);

    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: sudut,
          borderSide: BorderSide(color: c, width: w),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: skema,
      scaffoldBackgroundColor: latar,
      appBarTheme: AppBarTheme(
        backgroundColor: latar,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: skema.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: kartu,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 10),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: garis),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: kartu,
        border: border(garis),
        enabledBorder: border(garis),
        focusedBorder: border(skema.primary, 2),
        errorBorder: border(skema.error),
        focusedErrorBorder: border(skema.error, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: sudut),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: sudut),
          side: BorderSide(color: garis),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: kartu,
        surfaceTintColor: Colors.transparent,
        indicatorColor: skema.primaryContainer,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: skema.primary,
        foregroundColor: skema.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: kartu,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}