import 'package:flutter/material.dart';

class AppColors {
  // ─── Superficies ───
  static const Color background = Color(0xFFFFFFFF);
  static const Color surfaceContainerLowest = Color(0xFFF8FAFC);   // slate-50
  static const Color surfaceContainerLow = Color(0xFFF1F5F9);      // slate-100
  static const Color surfaceContainerHighest = Color(0xFFE2E8F0);  // slate-200

  // ─── Texto ───
  static const Color onSurface = Color(0xFF0F172A);          // slate-900 (más oscuro = más contraste)
  static const Color onSurfaceVariant = Color(0xFF334155);    // slate-700 (subió de 500 a 700)
  static const Color outline = Color(0xFF64748B);             // slate-500 (subió de 400 a 500)

  // ─── Bordes (VISIBLE de verdad) ───
  static const Color border = Color(0xFFCBD5E1);             // slate-300, borde sólido estándar
  static const Color borderStrong = Color(0xFF94A3B8);        // slate-400, borde enfatizado

  // ─── Primario — Azul ObrasCheck ───
  static const Color primaryContainer = Color(0xFF1D4ED8);    // blue-700
  static const Color inversePrimary = Color(0xFF1E40AF);      // blue-800
  static const Color onPrimaryContainer = Color(0xFFFFFFFF);
  static const Color primary = Color(0xFF2563EB);             // blue-600
  static const Color secondary = Color(0xFF475569);           // slate-600

  // ─── Semánticos (estos SÍ se mantienen con color propio) ───
  static const Color success = Color(0xFF059669);
  static const Color successLight = Color(0xFF10B981);
  static const Color warning = Color(0xFFD97706);
  static const Color warningLight = Color(0xFFF59E0B);
  static const Color error = Color(0xFFDC2626);
  static const Color errorDark = Color(0xFFB91C1C);

  // ─── Acentos funcionales → MONOCROMÁTICOS ───
  static const Color materialAccent = Color(0xFF2563EB);      // blue-600 (era sky, ahora es azul puro)
  static const Color laborAccent = Color(0xFF1E40AF);          // blue-800 (era verde, ahora azul oscuro)
  static const Color quoteAccent = Color(0xFF475569);          // slate-600 (era naranja, ahora gris)

  // ─── Spacing & Radius — ANGULAR ───
  static const double radiusSm = 3;
  static const double radiusMd = 5;
  static const double radiusLg = 7;
  static const double radiusXl = 8;

  static const double paddingPage = 20;
  static const double paddingCard = 16;
}
