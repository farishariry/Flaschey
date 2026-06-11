import 'package:flutter/material.dart';

/// ============================================================
/// APP COLORS - FLASCHEY
/// ============================================================
/// Ganti nilai HEX di bawah ini sesuai color palette kamu!
/// Format: Color(0xFFXXXXXX) - XX = nilai HEX warna
/// Contoh: biru #2196F3 → Color(0xFF2196F3)
/// ============================================================

class AppColors {
  AppColors._();

  // ----- PRIMARY BRAND COLORS -----
  // Ganti dengan warna utama brand Flaschey kamu
  static const Color primary = Color(0xFF2A4D88);        // Warna utama (biru)
  static const Color primaryLight = Color(0xFF7C94B8);   // Versi lebih terang
  static const Color primaryDark = Color(0xFF233F6D);    // Versi lebih gelap

  // ----- SECONDARY / ACCENT -----
  static const Color secondary = Color(0xFF7C94B8);      // Aksen (teal/hijau air)
  static const Color secondaryLight = Color(0xFF80FFDF);
  static const Color secondaryDark = Color(0xFF009E7F);

  // ----- BACKGROUND -----
  static const Color background = Color(0xFF2A4D88);     // Background utama (gelap)
  static const Color surface = Color(0xFF16161E);        // Card, sheet, dll
  static const Color surfaceVariant = Color(0xFF1E1E2A); // Versi sedikit lebih terang

  // ----- TEXT -----
  static const Color textPrimary = Color(0xFFD9D9D8);    // Teks utama
  static const Color textSecondary = Color(0xFFB1BBC8);  // Teks sekunder/subtitle
  static const Color textHint = Color(0xFF5A5A6E);       // Placeholder, hint

  // ----- STATUS -----
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFFF5252);
  static const Color info = Color(0xFF2196F3);

  // ----- SPECIAL -----
  static const Color streakFire = Color(0xFFFF6B35);     // Warna streak/api
  static const Color gold = Color(0xFFFFD700);           // Badge emas
  static const Color silver = Color(0xFFC0C0C0);         // Badge perak
  static const Color bronze = Color(0xFFCD7F32);         // Badge perunggu

  // ----- GRADIENTS -----
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [surface, surfaceVariant],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient waterGradient = LinearGradient(
    colors: [Color(0xFF1E90FF), Color(0xFF00D4AA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ----- BORDER & DIVIDER -----
  static const Color border = Color(0xFF2A2A3A);
  static const Color divider = Color(0xFF1E1E2A);

  // ----- OVERLAY -----
  static const Color overlay = Color(0x80000000); // hitam 50% transparan
  static const Color shimmerBase = Color(0xFF1E1E2A);
  static const Color shimmerHighlight = Color(0xFF2A2A3A);
}
