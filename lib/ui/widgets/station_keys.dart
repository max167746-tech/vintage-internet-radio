import 'package:flutter/material.dart';

import '../../data/stations.dart';
import '../../services/radio_engine.dart';
import '../theme.dart';

/// The 2×2 ivory station keys with orange indicator LEDs.
class StationKeys extends StatelessWidget {
  const StationKeys({super.key, required this.engine});

  final RadioEngine engine;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        return Column(
          children: [
            Row(
              children: [
                _IvoryKey(
                  engine: engine,
                  index: 0,
                  station: kStations[0],
                ),
                const SizedBox(width: 12),
                _IvoryKey(
                  engine: engine,
                  index: 1,
                  station: kStations[1],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _IvoryKey(
                  engine: engine,
                  index: 2,
                  station: kStations[2],
                ),
                const SizedBox(width: 12),
                _IvoryKey(
                  engine: engine,
                  index: 3,
                  station: kStations[3],
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _IvoryKey extends StatelessWidget {
  const _IvoryKey({
    required this.engine,
    required this.index,
    required this.station,
  });

  final RadioEngine engine;
  final int index;
  final Station station;

  @override
  Widget build(BuildContext context) {
    final selected = engine.isOn && engine.stationIndex == index;
    final busy = selected && engine.isBusy;
    final playing = selected && engine.isPlaying;

    return Expanded(
      child: GestureDetector(
        onTap: () => engine.tune(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 64,
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFF7EFDC), Color(0xFFE2D2AF)],
                  )
                : const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFF2E8D5), Color(0xFFCFC0A0)],
                  ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? VT.brassLight : VT.ivoryDark,
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0x88000000),
                blurRadius: selected ? 3 : 6,
                offset: Offset(0, selected ? 1 : 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: VT.woodMid,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        fontFamily: VT.fontFamilyDigits,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Text(
                          '${station.frequencyLabel} MHz',
                          style: const TextStyle(
                            color: VT.brassDark,
                            fontSize: 10,
                            fontFamily: VT.fontFamilyDigits,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            station.persianName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: VT.woodMid,
                              fontSize: 11,
                              fontFamily: VT.fontFamilyFa,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 7,
                right: 8,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: playing || busy
                        ? VT.ledOrange
                        : const Color(0xFF5A3312),
                    boxShadow: playing || busy
                        ? const [
                            BoxShadow(
                              color: Color(0xAAFF7A1A),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
