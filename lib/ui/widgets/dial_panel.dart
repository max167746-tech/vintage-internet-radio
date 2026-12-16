import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/stations.dart';
import '../../services/radio_engine.dart';
import '../theme.dart';

/// The top glass screen: magic eye, LIVE badge, settings gear, four station
/// rows with frequency scales, the red tuning needle and the animated
/// equalizer strip.
class DialPanel extends StatefulWidget {
  const DialPanel({super.key, required this.engine, required this.onSettings});

  final RadioEngine engine;
  final VoidCallback onSettings;

  @override
  State<DialPanel> createState() => _DialPanelState();
}

class _DialPanelState extends State<DialPanel> with SingleTickerProviderStateMixin {
  late final AnimationController _eq =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
        ..repeat();

  @override
  void dispose() {
    _eq.dispose();
    super.dispose();
  }

  /// Horizontal position (0..1) of a station's marker on the frequency scale.
  double _markerX(double frequency) => 0.42 + (frequency - 90.0) * (0.25 / 14.5);

  Color _statusColor(RadioEngine e) {
    switch (e.status) {
      case RadioStatus.playing:
        return VT.ledGreen;
      case RadioStatus.connecting:
        return VT.amber;
      case RadioStatus.error:
        return VT.ledRed;
      case RadioStatus.standby:
        return VT.textDim;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.engine,
      builder: (context, _) {
        final e = widget.engine;
        final needleX = _markerX(e.station.frequency);
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: VT.brass, width: 2),
            gradient: VT.glassGradient,
            boxShadow: const [
              BoxShadow(color: Color(0xAA000000), blurRadius: 10, offset: Offset(0, 3)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: Column(
                children: [
                  _buildHeader(e),
                  const SizedBox(height: 4),
                  Expanded(child: _buildRows(e, needleX)),
                  const SizedBox(height: 6),
                  _buildFooter(e),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ----------------------------------------------------------------- header

  Widget _buildHeader(RadioEngine e) {
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          _magicEye(e),
          Expanded(
            child: Center(child: _liveBadge(e)),
          ),
          GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              widget.onSettings();
            },
            child: const Icon(Icons.settings, color: VT.textCream, size: 24),
          ),
        ],
      ),
    );
  }

  /// Glowing green magic-eye tube (top-left of the glass).
  Widget _magicEye(RadioEngine e) {
    final on = e.isOn;
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF06120A),
        border: Border.all(color: VT.brassDark, width: 3),
        boxShadow: on
            ? const [BoxShadow(color: Color(0x8839FF7A), blurRadius: 18, spreadRadius: 1)]
            : const [],
      ),
      child: Center(
        child: Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on ? VT.magicEye : VT.magicEyeDim,
            boxShadow: on
                ? const [BoxShadow(color: VT.magicEye, blurRadius: 10)]
                : const [],
          ),
        ),
      ),
    );
  }

  Widget _liveBadge(RadioEngine e) {
    final color = _statusColor(e);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: VT.brass, width: 1.5),
        color: const Color(0x59000000),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              boxShadow: [BoxShadow(color: color, blurRadius: 8)],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            e.statusText,
            style: const TextStyle(
              fontFamily: VT.fontFamilyUi,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: VT.textCream,
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------- rows

  Widget _buildRows(RadioEngine e, double needleX) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (int i = 0; i < kStations.length; i++)
                  _stationRow(e, i, constraints.maxWidth),
              ],
            ),
            // Red tuning needle spanning every row.
            Positioned(
              top: 0,
              bottom: 0,
              left: constraints.maxWidth * needleX,
              child: Container(
                width: 3,
                decoration: const BoxDecoration(
                  color: VT.needle,
                  boxShadow: [
                    BoxShadow(color: Color(0xAAFF3B1F), blurRadius: 8),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _stationRow(RadioEngine e, int index, double width) {
    final st = kStations[index];
    final active = e.isOn && e.stationIndex == index;
    final markerX = _markerX(st.frequency);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        HapticFeedback.selectionClick();
        if (!e.isOn) await e.powerOn();
        await e.tune(index);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            SizedBox(
              height: 22,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    '${st.name}  •  ${st.frequencyLabel} MHz',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: VT.fontFamilyUi,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: active ? VT.textCream : VT.textDim,
                      shadows: active
                          ? const [Shadow(color: VT.amberGlow, blurRadius: 10)]
                          : const [],
                    ),
                  ),
                  // Red indicator LED at the right edge of the row.
                  Positioned(
                    right: 0,
                    top: 4,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: active ? VT.ledRed : const Color(0xFF3A0E08),
                        border: Border.all(color: const Color(0xFF522016), width: 1),
                        boxShadow: active
                            ? const [BoxShadow(color: VT.ledRed, blurRadius: 9)]
                            : const [],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            _frequencyScale(active, markerX, width),
          ],
        ),
      ),
    );
  }

  /// Gold frequency scale with tick marks and the amber station marker.
  Widget _frequencyScale(bool active, double markerX, double width) {
    return SizedBox(
      height: 18,
      width: double.infinity,
      child: Stack(
        children: [
          // Scale bar with ticks.
          Positioned(
            top: 7,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Container(height: 3, color: VT.brassDark),
                const SizedBox(height: 2),
                SizedBox(
                  height: 5,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (int i = 0; i < 26; i++)
                        Container(
                          width: 1.4,
                          color: i % 5 == 0 ? VT.brass : VT.brassDark,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Amber marker under the needle.
          Positioned(
            left: width * markerX - 5,
            top: 1,
            child: Container(
              width: 10,
              height: 15,
              decoration: BoxDecoration(
                color: active ? VT.amber : VT.amberDim,
                borderRadius: BorderRadius.circular(2),
                boxShadow: active
                    ? const [BoxShadow(color: VT.amberGlow, blurRadius: 8)]
                    : const [],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------- footer

  Widget _buildFooter(RadioEngine e) {
    return SizedBox(
      height: 30,
      child: Row(
        children: [
          Expanded(child: _equalizer(e)),
          const SizedBox(width: 10),
          Text(
            'VOL: ${e.volume.round()}%',
            style: const TextStyle(
              fontFamily: VT.fontFamilyUi,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: VT.textCream,
            ),
          ),
        ],
      ),
    );
  }

  /// Animated amber equalizer bars; falls still when the radio is off.
  Widget _equalizer(RadioEngine e) {
    const bars = 30;
    return AnimatedBuilder(
      animation: _eq,
      builder: (context, _) {
        final t = _eq.value * 2 * math.pi;
        final playing = e.isPlaying;
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (int i = 0; i < bars; i++)
              Container(
                width: 4,
                height: playing
                    ? 6 +
                        20 *
                            (0.25 +
                                0.75 * (0.5 + 0.5 * math.sin(t * (1.3 + i * 0.13) + i * 0.7)))
                    : 6,
                decoration: BoxDecoration(
                  color: playing ? VT.amber : VT.amberDim,
                  borderRadius: BorderRadius.circular(1),
                  boxShadow: playing
                      ? const [BoxShadow(color: Color(0x88FF8C1A), blurRadius: 4)]
                      : const [],
                ),
              ),
          ],
        );
      },
    );
  }
}
