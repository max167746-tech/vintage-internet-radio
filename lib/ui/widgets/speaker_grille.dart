import 'package:flutter/material.dart';

import '../theme.dart';

/// Bronze woven speaker grille with a centered brass nameplate reading
/// `CLASSIC INTERNET RADIO • 4 BANDS`.
class SpeakerGrille extends StatelessWidget {
  const SpeakerGrille({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: VT.bronzeDark, width: 1.4),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF2E2417), Color(0xFF1C150D)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x88000000),
            blurRadius: 7,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Stack(
          children: [
            // Woven bronze texture.
            Positioned.fill(
              child: CustomPaint(painter: _WeavePainter()),
            ),
            // Vignette so the weave recedes at the edges.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.1,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.35),
                    ],
                    stops: const [0.55, 1.0],
                  ),
                ),
              ),
            ),
            // Brass nameplate with side screws.
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  gradient: VT.brassGradient,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: VT.brassDark, width: 1.2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x99000000),
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _plateScrew(),
                    const SizedBox(width: 8),
                    const Text(
                      'CLASSIC INTERNET RADIO • 4 BANDS',
                      style: TextStyle(
                        color: Color(0xFF241505),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.6,
                        fontFamily: VT.fontFamilyDigits,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _plateScrew(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paints a woven lattice: bronze strips in both directions with a highlight
/// edge, reading as braided metal mesh.
class _WeavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const double cell = 6.5;
    final stripPaint = Paint()
      ..color = const Color(0xFF7A5C38)
      ..style = PaintingStyle.fill;
    final stripLightPaint = Paint()
      ..color = const Color(0xFF9A7A4C)
      ..style = PaintingStyle.fill;
    final holePaint = Paint()
      ..color = const Color(0xFF120D08)
      ..style = PaintingStyle.fill;

    // Dark holes between the weave.
    for (double y = 0; y < size.height; y += cell) {
      for (double x = 0; x < size.width; x += cell) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x + 0.8, y + 0.8, cell - 1.6, cell - 1.6),
            const Radius.circular(1.2),
          ),
          holePaint,
        );
      }
    }

    // Horizontal woven strips with a light top edge.
    for (double y = 0; y < size.height; y += cell) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, y + cell * 0.28, size.width, cell * 0.44),
          const Radius.circular(1.5),
        ),
        stripPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, y + cell * 0.28, size.width, cell * 0.12),
          const Radius.circular(1.5),
        ),
        stripLightPaint,
      );
    }

    // Vertical woven strips crossing over.
    for (double x = 0; x < size.width; x += cell) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x + cell * 0.28, 0, cell * 0.44, size.height),
          const Radius.circular(1.5),
        ),
        stripPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x + cell * 0.28, 0, cell * 0.12, size.height),
          const Radius.circular(1.5),
        ),
        stripLightPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Widget _plateScrew() => Container(
      width: 5,
      height: 5,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: VT.brassGradient,
        border: Border.all(color: VT.brassDark, width: 0.8),
        boxShadow: const [
          BoxShadow(color: Color(0x55000000), blurRadius: 1.5),
        ],
      ),
    );
