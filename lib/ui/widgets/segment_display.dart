import 'package:flutter/material.dart';

import '../theme.dart';

/// A true 7-segment rendering of `MM:SS` in glowing amber, for the sleep
/// timer display.
class SevenSegmentDisplay extends StatelessWidget {
  const SevenSegmentDisplay({
    super.key,
    required this.text,
    this.fontSize = 30,
    this.onColor = VT.amber,
    this.offColor = VT.amberDim,
    this.glow = true,
  });

  final String text;
  final double fontSize;
  final Color onColor;
  final Color offColor;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(fontSize * (text.length * 0.95 + 0.4), fontSize * 2.0),
      painter: _SevenSegmentPainter(
        text: text,
        onColor: onColor,
        offColor: offColor,
        glow: glow,
      ),
    );
  }
}

class _SevenSegmentPainter extends CustomPainter {
  _SevenSegmentPainter({
    required this.text,
    required this.onColor,
    required this.offColor,
    required this.glow,
  });

  final String text;
  final Color onColor;
  final Color offColor;
  final bool glow;

  static const Map<String, List<String>> _segments = {
    '0': ['a', 'b', 'c', 'd', 'e', 'f'],
    '1': ['b', 'c'],
    '2': ['a', 'b', 'g', 'e', 'd'],
    '3': ['a', 'b', 'g', 'c', 'd'],
    '4': ['f', 'g', 'b', 'c'],
    '5': ['a', 'f', 'g', 'c', 'd'],
    '6': ['a', 'f', 'g', 'e', 'c', 'd'],
    '7': ['a', 'b', 'c'],
    '8': ['a', 'b', 'c', 'd', 'e', 'f', 'g'],
    '9': ['a', 'b', 'c', 'd', 'f', 'g'],
    '-': ['g'],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final digitCount = text.length;
    final digitW = size.width * 0.22;
    final colonW = size.width * 0.14;
    final h = size.height * 0.80;
    final top = size.height * 0.10;

    double x = size.width * 0.02;
    for (int i = 0; i < digitCount; i++) {
      final ch = text[i];
      if (ch == ':') {
        _paintColon(canvas, x, colonW, top, h);
        x += colonW;
        continue;
      }
      _paintDigit(canvas, x, digitW, top, h, ch);
      x += digitW + digitW * 0.12;
    }
  }

  void _paintDigit(Canvas canvas, double x, double w, double top, double h,
      String ch) {
    final on = _segments[ch] ?? const [];
    final t = 4.5; // segment thickness
    final inset = t * 0.6;

    final segRects = <String, Rect>{
      'a': Rect.fromLTWH(x + inset, top, w - 2 * inset, t),
      'b': Rect.fromLTWH(x + w - t, top + inset, t, h / 2 - 2 * inset),
      'c': Rect.fromLTWH(x + w - t, top + h / 2 + inset, t, h / 2 - 2 * inset),
      'd': Rect.fromLTWH(x + inset, top + h - t, w - 2 * inset, t),
      'e': Rect.fromLTWH(x, top + h / 2 + inset, t, h / 2 - 2 * inset),
      'f': Rect.fromLTWH(x, top + inset, t, h / 2 - 2 * inset),
      'g': Rect.fromLTWH(x + inset, top + h / 2 - t / 2, w - 2 * inset, t),
    };

    for (final entry in segRects.entries) {
      final lit = on.contains(entry.key);
      final rect = entry.value;
      final paint = Paint()
        ..style = PaintingStyle.fill
        ..color = lit ? onColor : offColor;
      if (lit && glow) {
        paint.maskFilter = const MaskFilter.blur(BlurStyle.solid, 3);
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.inflate(0.5), Radius.circular(t / 2)),
        paint,
      );
    }
  }

  void _paintColon(Canvas canvas, double x, double w, double top, double h) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = onColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 2);
    final r = w * 0.35;
    canvas.drawCircle(Offset(x + w / 2, top + h * 0.30), r, paint);
    canvas.drawCircle(Offset(x + w / 2, top + h * 0.70), r, paint);
  }

  @override
  bool shouldRepaint(covariant _SevenSegmentPainter oldDelegate) =>
      oldDelegate.text != text || oldDelegate.onColor != onColor;
}
