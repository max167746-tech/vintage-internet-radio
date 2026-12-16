import 'package:flutter/material.dart';

import '../theme.dart';

/// Woven bronze speaker grille with the CLASSIC INTERNET RADIO brass badge.
class SpeakerGrille extends StatelessWidget {
  const SpeakerGrille({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: VT.brassDark, width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0x88000000), blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const CustomPaint(painter: _WeavePainter()),
            Center(
              child: _brassBadge(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _brassBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: VT.brassGradient,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: VT.brassDark, width: 1.5),
        boxShadow: const [
          BoxShadow(color: Color(0xAA000000), blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _BadgeScrew(),
          const SizedBox(width: 10),
          const Text(
            'CLASSIC INTERNET RADIO  •  4 BANDS',
            maxLines: 1,
            style: TextStyle(
              fontFamily: VT.fontFamilyUi,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
              color: Color(0xFF241505),
            ),
          ),
          const SizedBox(width: 10),
          const _BadgeScrew(),
        ],
      ),
    );
  }
}

class _BadgeScrew extends StatelessWidget {
  const _BadgeScrew();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 7,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [Color(0xFF6E5228), Color(0xFF3A2A12)]),
      ),
    );
  }
}

/// Paints the woven fabric illusion: interlaced horizontal and vertical
/// bronze slats.
class _WeavePainter extends CustomPainter {
  const _WeavePainter();

  static const double cell = 13.0;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFF17100A);
    canvas.drawRect(Offset.zero & size, bg);

    final verticalA = Paint()..color = const Color(0xFF8A6B3F);
    final verticalB = Paint()..color = const Color(0xFF5E4527);
    final horizontalA = Paint()..color = const Color(0xFFA98A55);
    final horizontalB = Paint()..color = const Color(0xFF715232);

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & const Size(cell - 3, cell - 3),
      const Radius.circular(2.5),
    );

    // Vertical slats.
    for (double x = 2; x < size.width; x += cell) {
      final paint = ((x / cell).floor() % 2 == 0) ? verticalA : verticalB;
      for (double y = 2; y < size.height; y += cell) {
        canvas.drawRRect(rrect.shift(Offset(x, y)), paint);
      }
    }
    // Horizontal slats, offset by half a cell so the weave interlaces.
    for (double y = 2 + cell / 2; y < size.height; y += cell) {
      final paint = ((y / cell).floor() % 2 == 0) ? horizontalA : horizontalB;
      for (double x = 2 + cell / 2; x < size.width; x += cell) {
        canvas.drawRRect(rrect.shift(Offset(x, y)), paint);
      }
    }
    // Slight top-light vignette.
    final vignette = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x33000000), Color(0x00000000), Color(0x44000000)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, vignette);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
