import 'package:flutter/material.dart';

/// The vintage palette shared across every widget.
class VT {
  VT._();

  // Wood cabinet gradient (dark walnut).
  static const Color woodLight = Color(0xFF6B4226);
  static const Color woodMid = Color(0xFF4A2B16);
  static const Color woodDark = Color(0xFF2B170B);

  // Warm walnut control panels (middle deck).
  static const Color walnutLight = Color(0xFF7A4E2A);
  static const Color walnutMid = Color(0xFF5C3620);
  static const Color walnutDark = Color(0xFF3A2212);

  // Bronze / brass trim.
  static const Color brass = Color(0xFFB08D57);
  static const Color brassLight = Color(0xFFE2C089);
  static const Color brassDark = Color(0xFF6E5228);
  static const Color bronzeLight = Color(0xFFB99A6B);
  static const Color bronzeDark = Color(0xFF6B5133);

  // Screen glass (amber dial glass).
  static const Color glassTop = Color(0xFF2A1C0C);
  static const Color glassBottom = Color(0xFF15100A);
  static const Color glassFrame = Color(0xFF0E0A06);

  // Amber glow (segment display & equalizer).
  static const Color amber = Color(0xFFFFB347);
  static const Color amberGlow = Color(0xFFFF8C1A);
  static const Color amberDim = Color(0xFF5A3410);

  // Tuning needle.
  static const Color needle = Color(0xFFFF3B1F);

  // Magic eye tube.
  static const Color magicEye = Color(0xFF39FF7A);
  static const Color magicEyeDim = Color(0xFF14522B);

  // Ivory keys & LEDs.
  static const Color ivory = Color(0xFFF4EBD8);
  static const Color ivoryShade = Color(0xFFD8CBAE);
  static const Color ivoryDark = Color(0xFFC9BCA0);
  static const Color ledOrange = Color(0xFFFF7A1A);
  static const Color ledGreen = Color(0xFF39FF7A);
  static const Color ledRed = Color(0xFFFF3B30);

  // Text.
  static const Color textCream = Color(0xFFE8D9B5);
  static const Color textDim = Color(0xFF9C7E52);

  // Room background.
  static const Color roomDark = Color(0xFF231710);
  static const Color roomDeep = Color(0xFF120B06);

  static const LinearGradient woodGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [woodLight, woodMid, woodDark],
    stops: [0.0, 0.55, 1.0],
  );

  /// Warm walnut finish for the VOLUME / SLEEP TIMER panels.
  static const LinearGradient walnutGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [walnutLight, walnutMid, walnutDark],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient brassGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brassDark, brass, brassLight, brass],
    stops: [0.0, 0.4, 0.75, 1.0],
  );

  static const LinearGradient glassGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [glassTop, glassBottom],
  );

  static const LinearGradient ivoryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [ivory, ivoryShade],
  );

  static const fontFamilyUi = 'Vazirmatn';
  static const fontFamilyDigits = 'Orbitron';
}
