import 'package:flutter/material.dart';

import '../theme.dart';

/// The dark walnut cabinet shell that wraps the whole radio face: wood
/// gradient, brass trim, subtle top sheen and rounded corners.
class WoodCabinet extends StatelessWidget {
  const WoodCabinet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: VT.woodGradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: VT.brassDark, width: 2),
        boxShadow: const [
          BoxShadow(
            color: Color(0xB3000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Container(
        // Antique brass bezel ring framing the whole inner face.
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: VT.brass.withOpacity(0.65),
            width: 1.6,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Wood grain sheen.
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withOpacity(0.06),
                          Colors.transparent,
                          Colors.black.withOpacity(0.25),
                        ],
                        stops: const [0.0, 0.35, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
              // Vertical grain lines.
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _GrainPainter()),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(11),
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.10)
      ..strokeWidth = 1.2;

    final rnd = [0.14, 0.32, 0.47, 0.61, 0.78, 0.92];
    for (final f in rnd) {
      final x = size.width * f;
      canvas.drawLine(Offset(x, 0), Offset(x + 6, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Two small wooden feet under the cabinet.
class CabinetFeet extends StatelessWidget {
  const CabinetFeet({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _foot(),
        const SizedBox(width: 220),
        _foot(),
      ],
    );
  }

  Widget _foot() => Container(
        width: 26,
        height: 10,
        decoration: BoxDecoration(
          gradient: VT.woodGradient,
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(5)),
          border: Border.all(color: VT.woodDark, width: 1),
          boxShadow: const [
            BoxShadow(color: Color(0x88000000), blurRadius: 4, offset: Offset(0, 2)),
          ],
        ),
      );
}
