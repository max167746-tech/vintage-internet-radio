import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// Glowing amber 7-segment style display used for the sleep timer readout.
class SegmentDisplay extends StatelessWidget {
  const SegmentDisplay({super.key, required this.text, this.fontSize = 26});

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF120801),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: VT.brassDark, width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0x66000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: VT.fontFamilyDigits,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          letterSpacing: 2,
          color: VT.amber,
          height: 1.0,
          shadows: const [
            Shadow(color: VT.amberGlow, blurRadius: 14),
            Shadow(color: VT.amberGlow, blurRadius: 30),
          ],
        ),
      ),
    );
  }
}

/// Small brass push-button used across the middle deck.
class BrassButton extends StatelessWidget {
  const BrassButton({
    super.key,
    required this.label,
    required this.onTap,
    this.width = 44,
    this.height = 30,
    this.fontSize = 11,
  });

  final String label;
  final VoidCallback onTap;
  final double width;
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        width: width,
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: VT.brassGradient,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: VT.brassDark, width: 1),
          boxShadow: const [
            BoxShadow(color: Color(0x88000000), blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: VT.fontFamilyUi,
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF241505),
          ),
        ),
      ),
    );
  }
}
