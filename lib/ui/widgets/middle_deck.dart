import 'package:flutter/material.dart';

import '../../services/radio_engine.dart';
import '../theme.dart';
import 'segment_display.dart';

/// The middle console: brass volume fader (left) and the amber 7-segment
/// sleep timer (right).
class MiddleDeck extends StatelessWidget {
  const MiddleDeck({super.key, required this.engine});

  final RadioEngine engine;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0x33000000),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VT.brassDark, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: _VolumeFader(engine: engine),
          ),
          const SizedBox(width: 12),
          Container(width: 1.4, color: VT.brassDark),
          const SizedBox(width: 12),
          Expanded(
            flex: 7,
            child: _SleepTimer(engine: engine),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------- volume fader

class _VolumeFader extends StatelessWidget {
  const _VolumeFader({required this.engine});

  final RadioEngine engine;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'VOLUME  ${engine.volume.round()}',
              style: const TextStyle(
                color: VT.textCream,
                fontSize: 10,
                letterSpacing: 1.5,
                fontFamily: VT.fontFamilyDigits,
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 92,
              child: Row(
                children: [
                  // Brass slot with thumb
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final h = constraints.maxHeight;
                        final frac = engine.volume / 100;
                        return Stack(
                          alignment: Alignment.centerLeft,
                          children: [
                            Center(
                              child: Container(
                                width: 10,
                                height: h - 18,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF171008),
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(color: VT.brassDark),
                                ),
                              ),
                            ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              curve: Curves.easeOut,
                              margin: EdgeInsets.only(
                                top: (h - 26) * (1 - frac),
                                left: 0,
                              ),
                              height: 26,
                              child: Row(
                                children: [
                                  Container(
                                    width: 22,
                                    height: 26,
                                    decoration: BoxDecoration(
                                      gradient: VT.brassGradient,
                                      borderRadius: BorderRadius.circular(4),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x88000000),
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: Container(
                                        width: 14,
                                        height: 3,
                                        color: VT.brassDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _BrassMiniButton(
                        label: '−',
                        onTap: () => engine.volumeStep(-5),
                      ),
                      const SizedBox(height: 6),
                      _BrassMiniButton(
                        label: '+',
                        onTap: () => engine.volumeStep(5),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BrassMiniButton extends StatelessWidget {
  const _BrassMiniButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          gradient: VT.brassGradient,
          shape: BoxShape.circle,
          border: Border.all(color: VT.brassDark, width: 1.2),
          boxShadow: const [
            BoxShadow(color: Color(0x88000000), blurRadius: 3, offset: Offset(0, 2)),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: VT.woodDark,
            ),
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- sleep timer

class _SleepTimer extends StatelessWidget {
  const _SleepTimer({required this.engine});

  final RadioEngine engine;

  String get _display {
    final s = engine.sleepSeconds;
    final mm = (s ~/ 60).toString().padLeft(2, '0');
    final ss = (s % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'SLEEP  ${engine.sleepActive ? "ON" : "OFF"}',
              style: const TextStyle(
                color: VT.textCream,
                fontSize: 10,
                letterSpacing: 1.5,
                fontFamily: VT.fontFamilyDigits,
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF170D04),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: VT.brassDark),
                ),
                child: Center(
                  child: SevenSegmentDisplay(
                    text: engine.sleepActive ? _display : '00:00',
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _SleepChip(
                  label: '−۵',
                  onTap: () => engine.addSleep(-5),
                ),
                _SleepChip(
                  label: '+۵',
                  onTap: () => engine.addSleep(5),
                ),
                _SleepChip(
                  label: '15',
                  onTap: () => engine.clearSleepAndSet(15),
                ),
                _SleepChip(
                  label: '30',
                  onTap: () => engine.clearSleepAndSet(30),
                ),
                _SleepChip(
                  label: '45',
                  onTap: () => engine.clearSleepAndSet(45),
                ),
                _SleepChip(
                  label: '60',
                  onTap: () => engine.clearSleepAndSet(60),
                ),
                _SleepChip(
                  label: 'خاموش',
                  onTap: engine.clearSleep,
                  isFa: true,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _SleepChip extends StatelessWidget {
  const _SleepChip({
    required this.label,
    required this.onTap,
    this.isFa = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isFa;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
        decoration: BoxDecoration(
          gradient: VT.brassGradient,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: VT.brassDark, width: 1),
          boxShadow: const [
            BoxShadow(color: Color(0x66000000), blurRadius: 2, offset: Offset(0, 1)),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: isFa ? 10 : 11,
            fontWeight: FontWeight.bold,
            color: VT.woodDark,
            fontFamily: isFa ? VT.fontFamilyFa : VT.fontFamilyDigits,
          ),
        ),
      ),
    );
  }
}

extension _SleepSet on RadioEngine {
  /// Jump the sleep timer to a preset (resets any previous countdown).
  void clearSleepAndSet(int minutes) {
    clearSleep();
    addSleep(minutes);
  }
}
