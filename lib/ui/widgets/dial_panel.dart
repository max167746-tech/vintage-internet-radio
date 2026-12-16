import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/stations.dart';
import '../theme.dart';

/// The amber glowing glass dial: FM scale 88–108 MHz, station markers, the
/// animated red tuning needle, magic-eye tube, equalizer and status text.
class DialPanel extends StatelessWidget {
  const DialPanel({
    super.key,
    required this.frequency,
    required this.statusText,
    required this.isPlaying,
    required this.isBusy,
    required this.isOn,
  });

  final double frequency;
  final String statusText;
  final bool isPlaying;
  final bool isBusy;
  final bool isOn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: VT.amberGlass,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: VT.brass, width: 1.4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x55FF8C1A),
            blurRadius: 14,
            spreadRadius: 0.5,
          ),
          BoxShadow(color: Color(0x88000000), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const MagicEye(active: true),
              const SizedBox(width: 10),
              Expanded(
                child: StatusText(
                  text: statusText,
                  isPlaying: isPlaying,
                  isBusy: isBusy,
                  isOn: isOn,
                ),
              ),
              const SizedBox(width: 10),
              const EqualizerBars(active: true),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 96,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    CustomPaint(
                      size: Size(constraints.maxWidth, constraints.maxHeight),
                      painter: _DialPainter(),
                    ),
                    TuningNeedle(frequency: frequency),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Paints the FM scale: minor ticks every 0.5 MHz, labels every 4 MHz and an
/// amber dot for each of the four preset stations.
class _DialPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double left = 14;
    final double right = 14;
    final double usable = size.width - left - right;
    const double fMin = 88;
    const double fMax = 108;

    double xOf(double f) => left + (f - fMin) / (fMax - fMin) * usable;

    final tickPaint = Paint()
      ..color = const Color(0x99FFB347)
      ..strokeWidth = 1.2;
    final majorPaint = Paint()
      ..color = const Color(0xFFFFB347)
      ..strokeWidth = 2;
    final markerPaint = Paint()
      ..color = VT.amberGlow
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 1.5);

    final labelStyle = const TextStyle(
      color: Color(0xFFFFC97A),
      fontSize: 9,
      fontFamily: VT.fontFamilyDigits,
    );
    final fmStyle = const TextStyle(
      color: Color(0xFFB87A2E),
      fontSize: 11,
      fontWeight: FontWeight.bold,
      fontFamily: VT.fontFamilyDigits,
      letterSpacing: 3,
    );

    final scaleTop = size.height * 0.30;
    final scaleBottom = size.height * 0.66;

    // Baseline
    canvas.drawLine(
      Offset(left, scaleBottom),
      Offset(size.width - right, scaleBottom),
      majorPaint,
    );

    // Ticks + labels
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (double f = fMin; f <= fMax; f += 0.5) {
      final x = xOf(f);
      final isMajor = (f % 2 == 0);
      final isLabel = (f % 4 == 0);
      canvas.drawLine(
        Offset(x, scaleBottom),
        Offset(x, scaleBottom - (isMajor ? 14 : 7)),
        isMajor ? majorPaint : tickPaint,
      );
      if (isLabel) {
        tp.text = TextSpan(text: f.toStringAsFixed(0), style: labelStyle);
        tp.layout();
        tp.paint(canvas, Offset(x - tp.width / 2, scaleBottom + 4));
      }
    }

    // Station markers
    for (final st in kStations) {
      final x = xOf(st.frequency);
      canvas.drawCircle(Offset(x, scaleTop - 8), 2.6, markerPaint);
    }

    // "FM MHz" caption
    tp.text = TextSpan(text: 'FM  MHz', style: fmStyle);
    tp.layout();
    tp.paint(canvas, Offset(left, scaleTop - 26));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// The red/orange glowing tuning needle sliding to the tuned frequency.
class TuningNeedle extends StatelessWidget {
  const TuningNeedle({super.key, required this.frequency});

  final double frequency;

  @override
  Widget build(BuildContext context) {
    const fMin = 88.0, fMax = 108.0;
    final fraction =
        (((frequency - fMin) / (fMax - fMin)).clamp(0.0, 1.0)).toDouble();

    return TweenAnimationBuilder<double>(
      tween: Tween(end: fraction),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            return Stack(
              children: [
                Positioned(
                  left: (w - 14) * t + 7,
                  top: 6,
                  bottom: 14,
                  width: 3,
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
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: (w - 14) * t + 3,
                  bottom: 8,
                  width: 11,
                  height: 11,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: VT.brassGradient,
                      boxShadow: const [
                        BoxShadow(color: Color(0x99000000), blurRadius: 3),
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

/// The green magic-eye tuning tube, pulsing gently while playing.
class MagicEye extends StatefulWidget {
  const MagicEye({super.key, required this.active});

  final bool active;

  @override
  State<MagicEye> createState() => _MagicEyeState();
}

class _MagicEyeState extends State<MagicEye> with SingleTickerProviderStateMixin {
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
      width: 46,
      height: 46,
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
          final base = widget.active ? 0.35 : 0.08;
          final pulse = widget.active ? _controller.value * 0.45 : 0.0;
          final intensity = base + pulse;
          return Center(
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    VT.magicEye.withOpacity(intensity),
                    VT.magicEye.withOpacity(intensity * 0.25),
                  ],
                  stops: const [0.0, 1.0],
                ),
                boxShadow: widget.active
                    ? [
                        BoxShadow(
                          color: VT.magicEye.withOpacity(intensity * 0.7),
                          blurRadius: 12,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: widget.active
                  ? Center(
                      child: Container(
                        width: 6 + _controller.value * 8,
                        height: 6 + _controller.value * 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withOpacity(0.55),
                        ),
                      ),
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}

/// Status text: STANDBY / در حال اتصال... / پخش زنده
class StatusText extends StatelessWidget {
  const StatusText({
    super.key,
    required this.text,
    required this.isPlaying,
    required this.isBusy,
    required this.isOn,
  });

  final String text;
  final bool isPlaying;
  final bool isBusy;
  final bool isOn;

  @override
  Widget build(BuildContext context) {
    final isFa = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
    final style = TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.bold,
      fontFamily: isFa ? VT.fontFamilyFa : VT.fontFamilyDigits,
      color: !isOn
          ? VT.textDim
          : isBusy
              ? VT.amber
              : isPlaying
                  ? VT.magicEye
                  : const Color(0xFFFF6A4D),
      letterSpacing: isFa ? 0 : 2,
      shadows: [
        Shadow(
          color: !isOn
              ? Colors.transparent
              : (isPlaying ? VT.magicEye : VT.amberGlow).withOpacity(0.6),
          blurRadius: 8,
        ),
      ],
    );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Text(
        text,
        key: ValueKey(text),
        style: style,
        textDirection: isFa ? TextDirection.rtl : TextDirection.ltr,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// Four dancing equalizer bars, only animating while audio plays.
class EqualizerBars extends StatefulWidget {
  const EqualizerBars({super.key, required this.active});

  final bool active;

  @override
  State<EqualizerBars> createState() => _EqualizerBarsState();
}

class _EqualizerBarsState extends State<EqualizerBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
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
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(4, (i) {
            final t = _controller.value * math.pi * 2 + i * 1.1;
            final h = widget.active
                ? 10 + 16 * (0.5 + 0.5 * math.sin(t)) * (i % 2 == 0 ? 1.0 : 0.75)
                : 3.0;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Container(
                width: 5,
                height: h,
                decoration: BoxDecoration(
                  color: widget.active
                      ? VT.amber
                      : VT.amberDim,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: widget.active
                      ? const [
                          BoxShadow(
                            color: Color(0x77FF8C1A),
                            blurRadius: 6,
                          ),
                        ]
                      : null,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
