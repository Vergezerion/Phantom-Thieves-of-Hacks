import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design System eksak dari Figma PurnaSeduh.
/// Semua warna, border radius, dan gaya tipografi mengacu langsung pada aset Figma.
class AppTheme {
  // === Palet Warna Eksak Figma ===
  static const Color bgCream = Color(0xFFFBF5E7); // Background utama layar
  static const Color surfaceCard = Color(
    0xFFFFFDF7,
  ); // Kartu, input, tombol back, pill pasif
  static const Color surfaceBottomBar = Color(
    0xFFFFFCF4,
  ); // Bottom Navigation & Bottom Action Bar
  static const Color surfaceWarm = Color(
    0xFFF0E3C8,
  ); // Box info sekunder (stok, ringkasan)
  static const Color surfaceSand = Color(
    0xFFF2E6CB,
  ); // Tombol/badge sekunder lembut
  static const Color surfaceMapBg = Color(
    0xFFEBE3D0,
  ); // Latar belakang area peta

  static const Color textPrimary = Color(
    0xFF493324,
  ); // Teks utama, heading, ikon aktif
  static const Color primaryBrown = Color(
    0xFF60412D,
  ); // Tombol CTA utama, pin aktif
  static const Color textMuted = Color(
    0xFF7B6D5B,
  ); // Subjudul, placeholder, label muted

  static const Color borderDefault = Color(
    0xFFE2D6BA,
  ); // Border standar kartu & input
  static const Color borderSubtle = Color(
    0xFFF7EFDC,
  ); // Divider tipis & border halus
  static const Color borderBadge = Color(
    0xFFD5C4A3,
  ); // Border badge role header

  static const Color accentGold = Color(0xFFE5BC49); // Chip/filter aktif
  static const Color accentGoldSoft = Color(
    0xFFF8ECC6,
  ); // Badge role / highlight lembut
  static const Color accentGoldBg = Color(
    0xFFFBF0CC,
  ); // Pill/opsi terpilih (dengan border)
  static const Color accentGoldBorder = Color(
    0xFFBA963A,
  ); // Border opsi terpilih

  // === Alias Kompatibilitas (agar kode lama tetap terkompilasi sebelum migrasi tiap layar) ===
  static const Color primaryGreen = primaryBrown;
  static const Color darkGreen = textPrimary;
  static const Color lightGreen = accentGold;
  static const Color surfaceGreen = accentGoldSoft;

  static const Color coffeeBrown = primaryBrown;
  static const Color lightCoffee = textMuted;
  static const Color darkCoffee = textPrimary;

  static const Color backgroundLight = bgCream;
  static const Color cardLight = surfaceCard;
  static const Color textDark = textPrimary;

  // === Radius Eksak Figma ===
  static const double radiusSmall = 6.0; // Badge & role pill
  static const double radiusMedium =
      8.0; // Input, tombol back, CTA button, info box
  static const double radiusLarge =
      12.0; // Card utama, banner image, search bar

  // === Tipografi Eksak Figma ===
  /// Judul halaman editorial (Serif: "Pilih akun", "Jelajahi cafe", dll.)
  static TextStyle displaySerif({
    double fontSize = 30,
    FontWeight fontWeight = FontWeight.w500,
    Color color = textPrimary,
    double? height,
  }) {
    return GoogleFonts.cormorantGaramond(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height ?? 1.15,
    );
  }

  /// Logo teks "PurnaSeduh" di header
  static TextStyle brandLogo({
    double fontSize = 20,
    Color color = textPrimary,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      color: color,
      letterSpacing: -0.4,
    );
  }

  /// Teks body / UI standar (Sans-serif)
  static TextStyle body({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = textPrimary,
    double? height,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      primary: primaryBrown,
      onPrimary: surfaceCard,
      secondary: accentGold,
      onSecondary: textPrimary,
      surface: bgCream,
      onSurface: textPrimary,
      outline: borderDefault,
      outlineVariant: borderSubtle,
    );

    final defaultTextTheme = ThemeData.light().textTheme.apply(
      bodyColor: textPrimary,
      displayColor: textPrimary,
      fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bgCream,
      textTheme: defaultTextTheme,
      dividerColor: borderSubtle,
      appBarTheme: AppBarTheme(
        backgroundColor: bgCream,
        foregroundColor: textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: brandLogo(),
      ),
      cardTheme: CardThemeData(
        color: surfaceCard,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLarge),
          side: const BorderSide(color: borderDefault, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBrown,
          foregroundColor: surfaceCard,
          disabledBackgroundColor: borderDefault,
          disabledForegroundColor: textMuted,
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: const Size(double.infinity, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryBrown,
          backgroundColor: surfaceCard,
          side: const BorderSide(color: borderDefault, width: 1),
          elevation: 0,
          minimumSize: const Size(double.infinity, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMedium),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceCard,
        hintStyle: GoogleFonts.plusJakartaSans(fontSize: 14, color: textMuted),
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: borderDefault, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: borderDefault, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: primaryBrown, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMedium),
          borderSide: const BorderSide(color: Color(0xFFB3261E), width: 1),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surfaceBottomBar,
        indicatorColor: accentGoldSoft,
        selectedIconTheme: const IconThemeData(color: textPrimary),
        unselectedIconTheme: const IconThemeData(color: textMuted),
        selectedLabelTextStyle: GoogleFonts.plusJakartaSans(
          color: textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelTextStyle: GoogleFonts.plusJakartaSans(
          color: textMuted,
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surfaceBottomBar,
        selectedItemColor: textPrimary,
        unselectedItemColor: textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
