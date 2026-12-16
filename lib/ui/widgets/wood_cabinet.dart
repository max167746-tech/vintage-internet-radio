import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// The deep-walnut wooden cabinet that wraps the whole radio, with painted
/// wood-grain streaks, bronze trim and little cabinet feet.
class WoodCabinet extends StatelessWidget {
  const WoodCabinet({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      decoration: BoxDecoration(
        gradient: VT.woodGradient,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: VT.brass, width: 1.6),
        boxShadow: const [
          BoxShadow(
            color: Color(0xAA000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: CustomPaint(
          foregroundPainter: _WoodGrainPainter(),
          child: Padding(
            padding: padding ?? const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Paints subtle wavy wood-grain streaks over the cabinet gradient.
class _WoodGrainPainter extends CustomPainter {
  static final List<_Streak> _streaks = _generateStreaks();

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in _streaks) {
      final paint = Paint()
        ..color = s.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = s.width;
      final path = Path();
      path.moveTo(0, s.baseY * size.height);
      for (double x = 0; x <= size.width; x += 18) {
        path.quadraticBezierTo(
          x + 9,
          s.baseY * size.height + math.sin(x / 60 + s.phase) * s.amplitude,
          x + 18,
          s.baseY * size.height + math.sin((x + 18) / 60 + s.phase) * s.amplitude,
        );
      }
      canvas.drawPath(path, paint);
    }
    // A couple of knots for realism.
    final knotPaint = Paint()
      ..color = const Color(0x14000000)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.82, size.height * 0.16),
        width: 46,
        height: 16,
      ),
      knotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;

  static List<_Streak> _generateStreaks() {
    final rng = math.Random(7);
    return List.generate(14, (i) {
      final dark = i % 3 == 0;
      return _Streak(
        baseY: (i + 0.5) / 14 + rng.nextDouble() * 0.02,
        amplitude: 4 + rng.nextDouble() * 6,
        phase: rng.nextDouble() * math.pi * 2,
        width: dark ? 2.4 : 1.2,
        color: dark
            ? const Color(0x1C000000)
            : const Color(0x12FFFFFF),
      );
    });
  }
}

class _Streak {
  const _Streak({
    required this.baseY,
    required this.amplitude,
    required this.phase,
    required this.width,
    required this.color,
  });

  final double baseY;
  final double amplitude;
  final double phase;
  final double width;
  final Color color;
}

/// Brass cabinet feet under the body.
class CabinetFeet extends StatelessWidget {
  const CabinetFeet({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(
        3,
        (_) => Container(
          width: 46,
          height: 10,
          decoration: BoxDecoration(
            gradient: VT.brassGradient,
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(10),
              bottomRight: Radius.circular(10),
            ),
            boxShadow: const [
              BoxShadow(color: Color(0x66000000), blurRadius: 5, offset: Offset(0, 3)),
            ],
          ),
        ),
      ),
    );
  }
}
