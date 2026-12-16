import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/radio_engine.dart';
import '../theme.dart';

/// Four blank ivory station keys in a row. Each key carries a small amber LED
/// that lights up for the active station; tapping a key tunes to it.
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
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: _IvoryKey(
                  engine: engine,
                  index: i,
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
  const _IvoryKey({required this.engine, required this.index});

  final RadioEngine engine;
  final int index;

  @override
  Widget build(BuildContext context) {
    final active = engine.isOn && engine.stationIndex == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        HapticFeedback.selectionClick();
        await engine.tune(index);
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFFF6E3), VT.ivoryShade],
                )
              : VT.ivoryGradient,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: active ? VT.brass : VT.ivoryDark,
            width: active ? 1.6 : 1,
          ),
          boxShadow: [
            const BoxShadow(
              color: Color(0x88000000),
              blurRadius: 5,
              offset: Offset(0, 3),
            ),
            if (active)
              const BoxShadow(
                color: Color(0x55FFB347),
                blurRadius: 10,
                spreadRadius: 1,
              ),
          ],
        ),
        child: Column(
          children: [
            const SizedBox(height: 5),
            // Amber LED at the top of the key.
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active ? VT.amberGlow : const Color(0xFF4A3008),
                border: Border.all(
                  color: active ? VT.amber : const Color(0xFF332105),
                  width: 1,
                ),
                boxShadow: active
                    ? const [
                        BoxShadow(
                          color: Color(0xAAFF8C1A),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
            ),
            // Key body — deliberately blank, like a vintage preset key.
            Expanded(
              child: Center(
                child: Container(
                  width: 34,
                  height: 3,
                  decoration: BoxDecoration(
                    color: active ? VT.ivoryDark : const Color(0x55C9BCA0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
