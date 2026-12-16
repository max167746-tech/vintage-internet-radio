import 'package:flutter/material.dart';

import '../theme.dart';

/// The dark walnut tabletop cabinet: rounded body, antique brass inner
/// framing and two wooden feet at the bottom.
class WoodCabinet extends StatelessWidget {
  const WoodCabinet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Cabinet body.
        Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
          decoration: BoxDecoration(
            gradient: VT.woodGradient,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFF1A0D05), width: 2),
            boxShadow: const [
              BoxShadow(color: Color(0xCC000000), blurRadius: 30, offset: Offset(0, 14)),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: VT.brassGradient,
              boxShadow: const [
                BoxShadow(color: Color(0x55000000), blurRadius: 6),
              ],
            ),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: VT.woodGradient,
              ),
              child: child,
            ),
          ),
        ),
        // Wooden feet.
        const Positioned(
          left: 34,
          bottom: -14,
          child: _Foot(),
        ),
        const Positioned(
          right: 34,
          bottom: -14,
          child: _Foot(),
        ),
      ],
    );
  }
}

class _Foot extends StatelessWidget {
  const _Foot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 18,
      decoration: BoxDecoration(
        gradient: VT.woodGradient,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(8),
          bottomRight: Radius.circular(8),
          topLeft: Radius.circular(3),
          topRight: Radius.circular(3),
        ),
        border: Border.all(color: const Color(0xFF1A0D05), width: 1.5),
        boxShadow: const [
          BoxShadow(color: Color(0xAA000000), blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
    );
  }
}
