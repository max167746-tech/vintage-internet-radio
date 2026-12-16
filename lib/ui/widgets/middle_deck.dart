import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/radio_engine.dart';
import '../theme.dart';
import 'segment_display.dart';

/// The middle control deck: warm walnut VOLUME panel (left) and SLEEP TIMER
/// panel (right), both with corner screws.
class MiddleDeck extends StatelessWidget {
  const MiddleDeck({super.key, required this.engine});

  final RadioEngine engine;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _VolumePanel(engine: engine)),
        const SizedBox(width: 10),
        Expanded(child: _SleepPanel(engine: engine)),
      ],
    );
  }
}

// ---------------------------------------------------------------- shared

/// Warm walnut finished panel with brass trim and four corner screws.
class WalnutPanel extends StatelessWidget {
  const WalnutPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: VT.walnutGradient,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: VT.brassDark, width: 1.5),
        boxShadow: const [
          BoxShadow(color: Color(0x99000000), blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Stack(
        children: [
          // Subtle horizontal wood grain lines.
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CustomPaint(painter: _GrainPainter()),
            ),
          ),
          Padding(padding: const EdgeInsets.all(10), child: child),
          ..._screws(),
        ],
      ),
    );
  }

  List<Widget> _screws() => [
        const Positioned(left: 6, top: 6, child: _Screw()),
        const Positioned(right: 6, top: 6, child: _Screw()),
        const Positioned(left: 6, bottom: 6, child: _Screw()),
        const Positioned(right: 6, bottom: 6, child: _Screw()),
      ];
}

class _Screw extends StatelessWidget {
  const _Screw();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [VT.brassLight, VT.brassDark]),
        boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 2)],
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x14FFFFFF);
    for (double y = 4; y < size.height; y += 7) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y + 1.5), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Panel title (VOLUME / SLEEP TIMER).
class _PanelTitle extends StatelessWidget {
  const _PanelTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontFamily: VT.fontFamilyUi,
        fontSize: 12.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.6,
        color: VT.textCream,
      ),
    );
  }
}

// ---------------------------------------------------------------- volume

class _VolumePanel extends StatelessWidget {
  const _VolumePanel({required this.engine});

  final RadioEngine engine;

  @override
  Widget build(BuildContext context) {
    return WalnutPanel(
      child: Column(
        children: [
          const _PanelTitle('VOLUME'),
          const SizedBox(height: 6),
          Expanded(
            child: Row(
              children: [
                BrassButton(
                  label: '−',
                  width: 34,
                  height: 34,
                  fontSize: 18,
                  onTap: () => engine.volumeStep(-5),
                ),
                const SizedBox(width: 6),
                const Expanded(child: _VolumeSlider()),
                const SizedBox(width: 6),
                BrassButton(
                  label: '+',
                  width: 34,
                  height: 34,
                  fontSize: 16,
                  onTap: () => engine.volumeStep(5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Wood-cut slider with tick marks above and below the track.
class _VolumeSlider extends StatelessWidget {
  const _VolumeSlider();

  @override
  Widget build(BuildContext context) {
    final engine = RadioEngine.instance;
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const _Ticks(),
            SizedBox(
              height: 26,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 5,
                  activeTrackColor: VT.brass,
                  inactiveTrackColor: VT.brassDark,
                  thumbColor: VT.ivory,
                  overlayColor: const Color(0x33F4EBD8),
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                  trackShape: const RoundedRectSliderTrackShape(),
                ),
                child: Slider(
                  value: engine.volume.clamp(0, 100),
                  min: 0,
                  max: 100,
                  onChanged: (v) => engine.setVolume(v),
                ),
              ),
            ),
            const _Ticks(),
          ],
        );
      },
    );
  }
}

class _Ticks extends StatelessWidget {
  const _Ticks();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 8,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (int i = 0; i < 14; i++)
            Container(
              width: 1.2,
              height: i % 3 == 1 ? 8 : 5,
              color: VT.brassDark,
            ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ sleep timer

class _SleepPanel extends StatelessWidget {
  const _SleepPanel({required this.engine});

  final RadioEngine engine;

  String _fmt(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return WalnutPanel(
      child: Column(
        children: [
          const _PanelTitle('SLEEP TIMER'),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BrassButton(
                label: '-5m',
                width: 34,
                height: 34,
                onTap: () => engine.addSleep(-5),
              ),
              Expanded(
                child: AnimatedBuilder(
                  animation: engine,
                  builder: (context, _) => Center(
                    child: SegmentDisplay(
                      text: engine.sleepActive
                          ? _fmt(engine.sleepSeconds)
                          : '45:00',
                    ),
                  ),
                ),
              ),
              BrassButton(
                label: '+5m',
                width: 34,
                height: 34,
                onTap: () => engine.addSleep(5),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final preset in const ['OFF', '15m', '30m', '45m', '60m'])
                  _PresetButton(
                    label: preset,
                    engine: engine,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetButton extends StatelessWidget {
  const _PresetButton({required this.label, required this.engine});

  final String label;
  final RadioEngine engine;

  @override
  Widget build(BuildContext context) {
    return BrassButton(
      label: label,
      width: 42,
      height: 24,
      fontSize: 10,
      onTap: () {
        HapticFeedback.selectionClick();
        if (label == 'OFF') {
          engine.clearSleep();
        } else {
          final minutes = int.parse(label.replaceAll(RegExp(r'[^0-9]'), ''));
          engine.clearSleep();
          engine.addSleep(minutes);
        }
      },
    );
  }
}
