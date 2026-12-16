import 'package:flutter/material.dart';

/// The vintage palette shared across every widget.
class VT {
  VT._();

  // Wood cabinet gradient.
  static const Color woodLight = Color(0xFF5C3620);
  static const Color woodMid = Color(0xFF3E2212);
  static const Color woodDark = Color(0xFF24130A);

  // Bronze / brass trim.
  static const Color brass = Color(0xFFB08D57);
  static const Color brassLight = Color(0xFFE2C089);
  static const Color brassDark = Color(0xFF6E5228);

  // Amber glow (dial glass & segment display).
  static const Color amber = Color(0xFFFFB347);
  static const Color amberGlow = Color(0xFFFF8C1A);
  static const Color amberDim = Color(0xFF5A3410);

  // Tuning needle.
  static const Color needle = Color(0xFFFF3B1F);

  // Magic eye tube.
  static const Color magicEye = Color(0xFF39FF7A);

  // Ivory keys & LEDs.
  static const Color ivory = Color(0xFFF2E8D5);
  static const Color ivoryDark = Color(0xFFC9BCA0);
  static const Color ledOrange = Color(0xFFFF7A1A);
  static const Color ledGreen = Color(0xFF39FF7A);

  // Text.
  static const Color textCream = Color(0xFFE8D9B5);
  static const Color textDim = Color(0xFF9C7E52);

  static const LinearGradient woodGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [woodLight, woodMid, woodDark],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient brassGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brassDark, brass, brassLight, brass],
    stops: [0.0, 0.4, 0.75, 1.0],
  );

  static const LinearGradient amberGlass = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF3A1C05), Color(0xFF1E0E03)],
  );

  static const fontFamilyFa = 'Vazirmatn';
  static const fontFamilyDigits = 'Orbitron';
}
