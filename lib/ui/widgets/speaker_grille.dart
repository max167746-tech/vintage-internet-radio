import 'package:flutter/material.dart';

import '../theme.dart';

/// The bronze woven speaker grille with the CLASSIC INTERNET RADIO badge.
class SpeakerGrille extends StatelessWidget {
  const SpeakerGrille({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VT.brass, width: 1.4),
        boxShadow: const [
          BoxShadow(color: Color(0x66000000), blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const CustomPaint(
              size: Size(double.infinity, 96),
              painter: _WovenGrillePainter(),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                gradient: VT.brassGradient,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: VT.brassDark, width: 1),
                boxShadow: const [
                  BoxShadow(color: Color(0x88000000), blurRadius: 4),
                ],
              ),
              child: const Text(
                'CLASSIC INTERNET RADIO  •  4 BANDS',
                style: TextStyle(
                  color: VT.woodDark,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  fontFamily: VT.fontFamilyDigits,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paints a bronze woven-mesh pattern: dark backing, alternating horizontal
/// and vertical braided threads.
class _WovenGrillePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final backing = Paint()..color = const Color(0xFF17100A);
    canvas.drawRect(Offset.zero & size, backing);

    const cell = 9.0;

    // Vertical threads (bronze strips).
    for (double x = 0; x < size.width; x += cell) {
      final paint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7A5A2E), Color(0xFF3E2A12)],
        ).createShader(Rect.fromLTWH(x, 0, cell * 0.62, size.height));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x + 1.4, 0, cell * 0.62, size.height),
          const Radius.circular(2.6),
        ),
        paint,
      );
    }

    // Horizontal woven threads (dark weave shadows over the bronze).
    for (double y = 0; y < size.height; y += cell) {
      final offset = (y / cell).round() % 2 == 0 ? 0.0 : cell * 0.5;
      final paint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x88271808), Color(0x55170F06)],
        ).createShader(Rect.fromLTWH(0, y, size.width, cell * 0.45));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(offset + 1.4, y + 1.6, cell * 0.5, cell * 0.42),
          const Radius.circular(2.2),
        ),
        paint,
      );
    }

    // Soft vignette so the mesh feels recessed.
    final vignette = Paint()
      ..shader = RadialGradient(
        radius: 1.1,
        colors: [const Color(0x00000000), const Color(0x55000000)],
        stops: const [0.55, 1.0],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, vignette);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
