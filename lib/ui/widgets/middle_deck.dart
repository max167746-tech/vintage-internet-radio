import 'package:flutter/material.dart';

import '../../services/radio_engine.dart';
import '../theme.dart';
import 'segment_display.dart';

/// The middle console: two side-by-side dark walnut panels — VOLUME (left,
/// with a ticked brass slider fader between `-` and `+`) and SLEEP TIMER
/// (right, with `-5m` / amber seven-segment `45:00` / `+5m` and the
/// OFF / 15m / 30m / 45m / 60m preset keys). Each panel carries four corner
/// screws like real cabinet hardware.
class MiddleDeck extends StatelessWidget {
  const MiddleDeck({super.key, required this.engine});

  final RadioEngine engine;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _WalnutPanel(child: _VolumePanel(engine: engine)),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 6,
          child: _WalnutPanel(child: _SleepTimerPanel(engine: engine)),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------- walnut chassis

class _WalnutPanel extends StatelessWidget {
  const _WalnutPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        gradient: VT.walnutGradient,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: VT.brassDark, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x88000000),
            blurRadius: 7,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          child,
          // Four decorative corner screws.
          const _CornerScrew(alignment: Alignment.topLeft),
          const _CornerScrew(alignment: Alignment.topRight),
          const _CornerScrew(alignment: Alignment.bottomLeft),
          const _CornerScrew(alignment: Alignment.bottomRight),
        ],
      ),
    );
  }
}

class _CornerScrew extends StatelessWidget {
  const _CornerScrew({required this.alignment});

  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: VT.brassGradient,
          border: Border.all(color: VT.brassDark, width: 0.8),
          boxShadow: const [
            BoxShadow(color: Color(0x66000000), blurRadius: 2),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- volume panel

class _VolumePanel extends StatelessWidget {
  const _VolumePanel({required this.engine});

  final RadioEngine engine;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(
              child: Text(
                'VOLUME',
                style: TextStyle(
                  color: VT.textCream,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.5,
                  fontFamily: VT.fontFamilyDigits,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                BrassButton(
                  label: '-',
                  onTap: () => engine.volumeStep(-5),
                ),
                const SizedBox(width: 8),
                Expanded(child: _BrassSlider(engine: engine)),
                const SizedBox(width: 8),
                BrassButton(
                  label: '+',
                  onTap: () => engine.volumeStep(5),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// Horizontal brass slider fader: dark track, amber fill, double-bar brass
/// thumb, and engraved tick strips above and below the track.
class _BrassSlider extends StatelessWidget {
  const _BrassSlider({required this.engine});

  final RadioEngine engine;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final frac = (engine.volume / 100).clamp(0.0, 1.0).toDouble();
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: (d) {
                final v = ((d.localPosition.dx / w) * 100)
                    .clamp(0.0, 100.0)
                    .toDouble();
                engine.setVolume(v);
              },
              onTapUp: (d) {
                final v = ((d.localPosition.dx / w) * 100)
                    .clamp(0.0, 100.0)
                    .toDouble();
                engine.setVolume(v);
              },
              child: Column(
                children: [
                  const _TickStrip(height: 7),
                  SizedBox(
                    height: 26,
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        // Track.
                        Center(
                          child: Container(
                            width: w,
                            height: 9,
                            decoration: BoxDecoration(
                              color: const Color(0xFF171008),
                              borderRadius: BorderRadius.circular(4.5),
                              border: Border.all(color: VT.brassDark),
                            ),
                          ),
                        ),
                        // Filled part.
                        Center(
                          child: Container(
                            width: (w - 22) * frac + 11,
                            height: 9,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [VT.amberDim, VT.amberGlow],
                              ),
                              borderRadius: BorderRadius.circular(4.5),
                            ),
                          ),
                        ),
                        // Double-bar thumb.
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          curve: Curves.easeOut,
                          margin: EdgeInsets.only(left: (w - 22) * frac),
                          child: Container(
                            width: 22,
                            height: 24,
                            decoration: BoxDecoration(
                              gradient: VT.brassGradient,
                              borderRadius: BorderRadius.circular(3),
                              border: Border.all(
                                color: VT.brassDark,
                                width: 1.2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x99000000),
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Center(
                              child: SizedBox(
                                width: 12,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      width: 3.5,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        color: VT.woodDark,
                                        borderRadius:
                                            BorderRadius.circular(2),
                                      ),
                                    ),
                                    Container(
                                      width: 3.5,
                                      height: 16,
                                      decoration: BoxDecoration(
                                        color: VT.woodDark,
                                        borderRadius:
                                            BorderRadius.circular(2),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const _TickStrip(height: 7),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// A strip of small engraved vertical ticks above/below the slider track.
class _TickStrip extends StatelessWidget {
  const _TickStrip({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(13, (i) {
          final major = i % 3 == 0;
          return Container(
            width: 1.2,
            height: major ? height : height * 0.55,
            color: VT.brassDark.withOpacity(major ? 0.9 : 0.55),
          );
        }),
      ),
    );
  }
}

// ----------------------------------------------------------- sleep timer panel

class _SleepTimerPanel extends StatelessWidget {
  const _SleepTimerPanel({required this.engine});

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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(
              child: Text(
                'SLEEP TIMER',
                style: TextStyle(
                  color: VT.textCream,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2.5,
                  fontFamily: VT.fontFamilyDigits,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                BrassKey(
                  label: '-5m',
                  onTap: () => engine.addSleep(-5),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF170D04),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: VT.brassDark, width: 1.2),
                    boxShadow: const [
                      BoxShadow(color: Color(0x66000000), blurRadius: 4),
                    ],
                  ),
                  child: SevenSegmentDisplay(
                    text: engine.sleepActive ? _display : '45:00',
                    fontSize: 19,
                  ),
                ),
                const SizedBox(width: 8),
                BrassKey(
                  label: '+5m',
                  onTap: () => engine.addSleep(5),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                BrassKey(
                  label: 'OFF',
                  onTap: engine.clearSleep,
                  small: true,
                  active: !engine.sleepActive,
                ),
                for (final m in const [15, 30, 45, 60])
                  BrassKey(
                    label: '${m}m',
                    onTap: () {
                      engine.clearSleep();
                      engine.addSleep(m);
                    },
                    small: true,
                    active:
                        engine.sleepActive && engine.sleepSeconds == m * 60,
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// A rectangular brass key (rounded rect) — used for `-5m`, `+5m` and the
/// sleep presets. Lights up amber-highlighted when [active].
class BrassKey extends StatelessWidget {
  const BrassKey({
    super.key,
    required this.label,
    required this.onTap,
    this.small = false,
    this.active = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool small;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: small ? 8 : 10,
          vertical: small ? 5 : 7,
        ),
        decoration: BoxDecoration(
          gradient: VT.brassGradient,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: active ? VT.brassLight : VT.brassDark,
            width: 1.1,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x88000000),
              blurRadius: 3,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: small ? 11 : 12,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF241505),
            fontFamily: VT.fontFamilyDigits,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
