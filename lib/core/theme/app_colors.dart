import 'package:flutter/material.dart';

class AppColors {
  static const bgDeep = Color(0xFF041A13);
  static const bg = Color(0xFF06241B);
  static const surface = Color(0xFF0B3326);
  static const surfaceLight = Color(0xFF11442F);
  static const gold = Color(0xFFD4AF37);
  static const goldLight = Color(0xFFF1D98A);
  static const goldDark = Color(0xFF9C7A1E);
  static const cream = Color(0xFFF5EFD9);
  static const muted = Color(0xFFA9B8AE);

  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldLight, gold, goldDark],
  );

  static const bgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0A3A2A), bg, bgDeep],
  );
}
