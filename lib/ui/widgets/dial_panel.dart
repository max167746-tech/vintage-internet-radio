import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/stations.dart';
import '../../services/radio_engine.dart';
import '../theme.dart';

/// The top glass screen inside its antique-brass bezel: glowing magic-eye
/// tube, outlined LIVE pill, settings gear, four English station rows — each
/// with its own gold frequency scale and a red indicator LED on the right —
/// one red tuning needle sweeping across all scales, a compact equalizer and
/// the volume readout.
class DialPanel extends StatelessWidget {
  const DialPanel({super.key, required this.engine, required this.onSettings});

  final RadioEngine engine;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        return Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            // Antique brass bezel ring around the glass.
            gradient: VT.brassGradient,
            borderRadius: BorderRadius.circular(15),
            boxShadow: const [
              BoxShadow(color: Color(0x88000000), blurRadius: 10, offset: Offset(0, 3)),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            decoration: BoxDecoration(
              gradient: VT.glassGradient,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: VT.glassFrame, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // --- Top row: magic eye | LIVE pill | gear ---
                Row(
                  children: [
                    const MagicEye(active: true),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Center(
                        child: _StatusPill(engine: engine),
                      ),
                    ),
                    SizedBox(
                      width: 34,
                      height: 34,
                      child: IconButton(
                        tooltip: 'Settings',
                        padding: EdgeInsets.zero,
                        iconSize: 21,
                        icon: const Icon(
                          Icons.settings_outlined,
                          color: VT.brass,
                        ),
                        onPressed: onSettings,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // --- Station rows + sweeping needle ---
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Stack(
                        alignment: Alignment.centerLeft,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: List.generate(kStations.length, (i) {
                              return _StationBlock(
                                engine: engine,
                                index: i,
                              );
                            }),
                          ),
                          // One red needle sweeping across all four scales.
                          TuningNeedle(frequency: engine.station.frequency),
                        ],
                      );
                    },
                  ),
                ),
                // --- Equalizer + volume readout ---
                SizedBox(
                  height: 22,
                  child: Row(
                    children: [
                      Expanded(
                        child: Center(
                          child: EqualizerBars(
                            active: engine.isOn && engine.isPlaying,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'VOL: ${engine.volume.round()}%',
                        style: const TextStyle(
                          color: VT.textCream,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                          fontFamily: VT.fontFamilyDigits,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ------------------------------------------------------------- shared dial math

/// Horizontal mapping used by every scale and the needle so they align.
double dialFraction(double f) =>
    (((f - 88.0) / (108.0 - 88.0)).clamp(0.0, 1.0)).toDouble();

// ---------------------------------------------------------------- status pill

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.engine});

  final RadioEngine engine;

  @override
  Widget build(BuildContext context) {
    final Color dotColor;
    final Color textColor;
    if (!engine.isOn) {
      dotColor = VT.textDim;
      textColor = VT.textDim;
    } else if (engine.isPlaying) {
      dotColor = VT.ledGreen;
      textColor = VT.textCream;
    } else if (engine.isBusy) {
      dotColor = VT.amberGlow;
      textColor = VT.amber;
    } else {
      dotColor = VT.ledRed;
      textColor = VT.textCream;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3.5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: VT.brass.withOpacity(0.7), width: 1.1),
        color: const Color(0x22000000),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dotColor,
              boxShadow: [
                BoxShadow(
                  color: dotColor.withOpacity(0.85),
                  blurRadius: 7,
                  spreadRadius: 0.5,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            engine.statusText,
            style: TextStyle(
              color: textColor,
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
              fontFamily: VT.fontFamilyDigits,
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------- station blocks

class _StationBlock extends StatelessWidget {
  const _StationBlock({required this.engine, required this.index});

  final RadioEngine engine;
  final int index;

  @override
  Widget build(BuildContext context) {
    final st = kStations[index];
    final active = engine.isOn && engine.stationIndex == index;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => engine.tune(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Label row: centered name • frequency, red LED on the right.
            Row(
              children: [
                const SizedBox(width: 20),
                Expanded(
                  child: Center(
                    child: Text(
                      '${st.name}  •  ${st.frequencyLabel} MHz',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: active ? VT.textCream : VT.textDim,
                        fontSize: 13.5,
                        fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                        letterSpacing: 1.3,
                        fontFamily: VT.fontFamilyDigits,
                        shadows: active
                            ? const [
                                Shadow(
                                  color: Color(0x44FFD9A0),
                                  blurRadius: 6,
                                ),
                              ]
                            : null,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 20,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: active
                            ? VT.ledRed
                            : const Color(0xFF5A1410),
                        border: Border.all(
                          color: const Color(0xFF3A0C08),
                          width: 1,
                        ),
                        boxShadow: active
                            ? const [
                                BoxShadow(
                                  color: Color(0xAAFF3B30),
                                  blurRadius: 8,
                                  spreadRadius: 1,
                                ),
                              ]
                            : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            // Per-station gold frequency scale with glowing marker.
            SizedBox(
              height: 20,
              child: CustomPaint(
                painter: _RowScalePainter(
                  frequency: st.frequency,
                  active: active,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A gold horizontal ruler: thin baseline, ticks every 1 MHz (taller every
/// 2), and a glowing amber diamond at the station's frequency.
class _RowScalePainter extends CustomPainter {
  _RowScalePainter({required this.frequency, required this.active});

  final double frequency;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    const double pad = 16;
    final double usable = size.width - pad * 2;
    double xOf(double f) => pad + dialFraction(f) * usable;

    final baselinePaint = Paint()
      ..color = VT.brass.withOpacity(0.75)
      ..strokeWidth = 1.2;
    final tickPaint = Paint()
      ..color = VT.brass.withOpacity(0.55)
      ..strokeWidth = 1;
    final majorPaint = Paint()
      ..color = VT.brassLight
      ..strokeWidth = 1.4;

    final y = size.height * 0.55;
    canvas.drawLine(Offset(pad, y), Offset(size.width - pad, y), baselinePaint);

    for (double f = 88; f <= 108.01; f += 1) {
      final x = xOf(f);
      final isMajor = f % 2 == 0;
      canvas.drawLine(
        Offset(x, y),
        Offset(x, y - (isMajor ? 6 : 3)),
        isMajor ? majorPaint : tickPaint,
      );
    }

    // Glowing amber diamond marker at the station frequency.
    final mx = xOf(frequency);
    final glow = Paint()
      ..color = VT.amberGlow.withOpacity(active ? 0.45 : 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(Offset(mx, y), 5, glow);
    final diamond = Path()
      ..moveTo(mx, y - 4.5)
      ..lineTo(mx + 3.5, y)
      ..lineTo(mx, y + 4.5)
      ..lineTo(mx - 3.5, y)
      ..close();
    canvas.drawPath(
      diamond,
      Paint()
        ..color = active ? VT.amber : VT.amber.withOpacity(0.75)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _RowScalePainter old) =>
      old.frequency != frequency || old.active != active;
}

// ------------------------------------------------------------- tuning needle

/// One red vertical needle sweeping across all four station scales.
class TuningNeedle extends StatelessWidget {
  const TuningNeedle({super.key, required this.frequency});

  final double frequency;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: dialFraction(frequency)),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            const pad = 16.0;
            final x = pad + t * (w - pad * 2);
            return Stack(
              children: [
                Positioned(
                  left: x - 1.25,
                  top: 2,
                  bottom: 2,
                  width: 2.5,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFF5A2A), VT.needle],
                      ),
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xAAFF3B1F),
                          blurRadius: 10,
                          spreadRadius: 1.5,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

// ----------------------------------------------------------------- magic eye

/// The green glowing magic-eye tuning tube, pulsing gently.
class MagicEye extends StatefulWidget {
  const MagicEye({super.key, required this.active});

  final bool active;

  @override
  State<MagicEye> createState() => _MagicEyeState();
}

class _MagicEyeState extends State<MagicEye>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))
        ..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFF0E2413), Color(0xFF081409)],
        ),
        border: Border.all(color: VT.brassDark, width: 2),
        boxShadow: const [
          BoxShadow(color: Color(0x66000000), blurRadius: 4),
        ],
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final base = widget.active ? 0.5 : 0.16;
          final pulse = widget.active ? _controller.value * 0.3 : 0.0;
          final intensity = base + pulse;
          return Center(
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    VT.magicEye.withOpacity(intensity),
                    VT.magicEye.withOpacity(intensity * 0.2),
                  ],
                  stops: const [0.0, 1.0],
                ),
                boxShadow: [
                  BoxShadow(
                    color: VT.magicEye.withOpacity(intensity * 0.8),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: 6 + _controller.value * 4,
                  height: 6 + _controller.value * 4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withOpacity(0.55),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ------------------------------------------------------------ equalizer bars

/// Compact dancing equalizer bars, animating only while audio plays.
class EqualizerBars extends StatefulWidget {
  const EqualizerBars({super.key, required this.active});

  final bool active;

  @override
  State<EqualizerBars> createState() => _EqualizerBarsState();
}

class _EqualizerBarsState extends State<EqualizerBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))
        ..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return SizedBox(
          height: 18,
          width: 190,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(30, (i) {
              final t = _controller.value * math.pi * 2 + i * 0.7;
              final h = widget.active
                  ? 3 +
                      14 *
                          (0.5 +
                              0.5 * math.sin(t) *
                                  (0.6 + 0.4 * math.sin(t * 0.37 + i)))
                  : 2.5;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 0.8),
                child: Container(
                  width: 4,
                  height: h.clamp(2.5, 18.0).toDouble(),
                  decoration: BoxDecoration(
                    color: widget.active ? VT.amber : VT.amberDim,
                    borderRadius: BorderRadius.circular(1),
                    boxShadow: widget.active
                        ? const [
                            BoxShadow(
                              color: Color(0x66FF8C1A),
                              blurRadius: 3,
                            ),
                          ]
                        : null,
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
