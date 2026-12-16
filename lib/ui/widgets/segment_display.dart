import 'package:flutter/material.dart';

import '../theme.dart';

/// Amber seven-segment display. Renders digits, `:` and `-` with a warm glow,
/// mimicking a classic LED readout.
class SevenSegmentDisplay extends StatelessWidget {
  const SevenSegmentDisplay({
    super.key,
    required this.text,
    this.fontSize = 22,
    this.color = VT.amber,
  });

  final String text;
  final double fontSize;
  final Color color;

  static const Map<String, List<int>> _segments = {
    '0': [1, 1, 1, 1, 1, 1, 0],
    '1': [0, 1, 1, 0, 0, 0, 0],
    '2': [1, 1, 0, 1, 1, 0, 1],
    '3': [1, 1, 1, 1, 0, 0, 1],
    '4': [0, 1, 1, 0, 0, 1, 1],
    '5': [1, 0, 1, 1, 0, 1, 1],
    '6': [1, 0, 1, 1, 1, 1, 1],
    '7': [1, 1, 1, 0, 0, 0, 0],
    '8': [1, 1, 1, 1, 1, 1, 1],
    '9': [1, 1, 1, 1, 0, 1, 1],
    '-': [0, 0, 0, 0, 0, 0, 1],
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < text.length; i++)
          _Glyph(
            ch: text[i],
            fontSize: fontSize,
            color: color,
            isColon: text[i] == ':',
          ),
      ],
    );
  }
}

class _Glyph extends StatelessWidget {
  const _Glyph({
    required this.ch,
    required this.fontSize,
    required this.color,
    required this.isColon,
  });

  final String ch;
  final double fontSize;
  final Color color;
  final bool isColon;

  @override
  Widget build(BuildContext context) {
    if (isColon) {
      final dot = fontSize * 0.14;
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: fontSize * 0.06),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dot(dot),
            SizedBox(height: fontSize * 0.18),
            _dot(dot),
          ],
        ),
      );
    }
    final seg = SevenSegmentDisplay._segments[ch] ??
        SevenSegmentDisplay._segments['-']!;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: fontSize * 0.04),
      child: SizedBox(
        width: fontSize * 0.62,
        height: fontSize * 1.1,
        child: CustomPaint(
          painter: _SevenSegPainter(
            segments: seg,
            color: color,
            offColor: const Color(0x22FFB347),
            thickness: fontSize * 0.12,
          ),
        ),
      ),
    );
  }

  Widget _dot(double d) => Container(
        width: d,
        height: d,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [BoxShadow(color: color.withOpacity(0.7), blurRadius: 5)],
        ),
      );
}

class _SevenSegPainter extends CustomPainter {
  _SevenSegPainter({
    required this.segments,
    required this.color,
    required this.offColor,
    required this.thickness,
  });

  final List<int> segments;
  final Color color;
  final Color offColor;
  final double thickness;

  @override
  void paint(Canvas canvas, Size size) {
    const double g = 1.5; // segment gap
    final double w = size.width;
    final double h = size.height;
    final double mid = h / 2;

    final onPaint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round;
    final offPaint = Paint()
      ..color = offColor
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round;

    void seg(int index, Offset a, Offset b) {
      final paint = segments[index] == 1 ? onPaint : offPaint;
      canvas.drawLine(a, b, paint);
      if (segments[index] == 1) {
        canvas.drawLine(a, b, Paint()..color = color.withOpacity(0.35)
          ..strokeWidth = thickness * 2.2 ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
      }
    }

    // a top, b top-right, c bottom-right, d bottom,
    // e bottom-left, f top-left, g middle.
    seg(0, Offset(g, 0), Offset(w - g, 0));
    seg(1, Offset(w, g), Offset(w, mid - g));
    seg(2, Offset(w, mid + g), Offset(w, h - g));
    seg(3, Offset(g, h), Offset(w - g, h));
    seg(4, Offset(0, mid + g), Offset(0, h - g));
    seg(5, Offset(0, g), Offset(0, mid - g));
    seg(6, Offset(g, mid), Offset(w - g, mid));
  }

  @override
  bool shouldRepaint(covariant _SevenSegPainter old) =>
      old.segments.toString() != segments.toString() || old.color != color;
}

/// A small round brass push button with an engraved label (`-`, `+`...).
class BrassButton extends StatelessWidget {
  const BrassButton({
    super.key,
    required this.label,
    required this.onTap,
    this.size = 34,
    this.fontSize = 12,
  });

  final String label;
  final VoidCallback onTap;
  final double size;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: VT.brassGradient,
          shape: BoxShape.circle,
          border: Border.all(color: VT.brassDark, width: 1.2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x88000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
            BoxShadow(
              color: Color(0x44FFE9B8),
              blurRadius: 1,
              offset: Offset(0, -1),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF241505),
              fontFamily: VT.fontFamilyDigits,
            ),
          ),
        ),
      ),
    );
  }
}
