import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/radio_engine.dart';
import '../theme.dart';

/// Four tactile ivory station keys along the bottom — no text labels.
/// Tapping a key selects the station and lights its LED; the corresponding
/// red indicator in the dial panel lights up too.
class StationKeys extends StatelessWidget {
  const StationKeys({super.key, required this.engine});

  final RadioEngine engine;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        return Row(
          children: [
            for (int i = 0; i < 4; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _IvoryKey(
                  active: engine.isOn && engine.stationIndex == i,
                  onTap: () async {
                    HapticFeedback.mediumImpact();
                    if (!engine.isOn) await engine.powerOn();
                    await engine.tune(i);
                  },
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _IvoryKey extends StatelessWidget {
  const _IvoryKey({required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          gradient: active ? VT.ivoryGradient : const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE3D9C2), Color(0xFFC4B899)],
          ),
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: const Color(0xFF8F8266), width: 1),
          boxShadow: [
            BoxShadow(
              color: const Color(0xAA000000),
              blurRadius: active ? 6 : 4,
              offset: Offset(0, active ? 1 : 3),
            ),
            if (active)
              const BoxShadow(color: Color(0x55FFB347), blurRadius: 14, spreadRadius: 1),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Small amber status LED on the key.
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? VT.ledOrange : const Color(0xFF8A7A5C),
                boxShadow: active
                    ? const [BoxShadow(color: VT.ledOrange, blurRadius: 8)]
                    : const [],
              ),
            ),
            const SizedBox(height: 6),
            // Key slot line.
            Container(
              width: 34,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF7C6F52),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
