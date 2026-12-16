import 'package:flutter/material.dart';

import '../services/radio_engine.dart';
import 'settings_sheet.dart' show showSettingsSheet;
import 'theme.dart';
import 'widgets/dial_panel.dart';
import 'widgets/middle_deck.dart';
import 'widgets/speaker_grille.dart';
import 'widgets/station_keys.dart';
import 'widgets/wood_cabinet.dart';

/// The full skeuomorphic radio face.
class RadioScreen extends StatelessWidget {
  const RadioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final engine = RadioEngine.instance;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0703),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: engine,
          builder: (context, _) {
            return Column(
              children: [
                Expanded(
                  child: WoodCabinet(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Top row: model plate + settings gear
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'VINTAGE  VR-1962',
                                style: TextStyle(
                                  color: VT.textDim,
                                  fontSize: 11,
                                  letterSpacing: 3,
                                  fontFamily: VT.fontFamilyDigits,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'تنظیمات',
                              icon: const Icon(
                                Icons.settings_outlined,
                                color: VT.brass,
                                size: 22,
                              ),
                              onPressed: () => showSettingsSheet(context),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        DialPanel(
                          frequency: engine.station.frequency,
                          statusText: engine.statusText,
                          isPlaying: engine.isPlaying,
                          isBusy: engine.isBusy,
                          isOn: engine.isOn,
                        ),
                        const SizedBox(height: 14),
                        MiddleDeck(engine: engine),
                        const SizedBox(height: 14),
                        const SpeakerGrille(),
                        const SizedBox(height: 14),
                        Expanded(
                          child: Center(
                            child: StationKeys(engine: engine),
                          ),
                        ),
                        const SizedBox(height: 10),
                        PowerBar(engine: engine),
                      ],
                    ),
                  ),
                ),
                const CabinetFeet(),
                const SizedBox(height: 6),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Brass POWER key with green LED.
class PowerBar extends StatelessWidget {
  const PowerBar({super.key, required this.engine});

  final RadioEngine engine;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: () {
          if (engine.isOn) {
            engine.powerOff();
          } else {
            engine.powerOn();
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            gradient: VT.brassGradient,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: VT.brassDark, width: 1.4),
            boxShadow: const [
              BoxShadow(
                color: Color(0x99000000),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: engine.isOn ? VT.ledGreen : const Color(0xFF173417),
                  boxShadow: engine.isOn
                      ? const [
                          BoxShadow(
                            color: Color(0xAA39FF7A),
                            blurRadius: 9,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                engine.isOn ? 'خاموش (POWER)' : 'روشن (POWER)',
                style: const TextStyle(
                  color: VT.woodDark,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  fontFamily: VT.fontFamilyFa,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
