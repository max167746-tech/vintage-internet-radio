import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/radio_engine.dart';
import 'settings_sheet.dart';
import 'theme.dart';
import 'widgets/dial_panel.dart';
import 'widgets/middle_deck.dart';
import 'widgets/speaker_grille.dart';
import 'widgets/station_keys.dart';
import 'widgets/wood_cabinet.dart';

/// The full radio screen: cabinet, dial, control deck, speaker, keys, power.
class RadioScreen extends StatefulWidget {
  const RadioScreen({super.key});

  @override
  State<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends State<RadioScreen> {
  final RadioEngine _engine = RadioEngine.instance;

  @override
  void initState() {
    super.initState();
    _engine.addListener(_onEngineChanged);
  }

  @override
  void dispose() {
    _engine.removeListener(_onEngineChanged);
    super.dispose();
  }

  void _onEngineChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _openSettings() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SettingsSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.2),
            radius: 1.3,
            colors: [VT.roomDark, VT.roomDeep],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: WoodCabinet(
                  child: Column(
                    children: [
                      // Top glass dial screen.
                      Expanded(
                        flex: 46,
                        child: DialPanel(
                          engine: _engine,
                          onSettings: _openSettings,
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Volume + sleep timer walnut panels.
                      SizedBox(
                        height: 132,
                        child: MiddleDeck(engine: _engine),
                      ),
                      const SizedBox(height: 10),
                      // Woven speaker grille.
                      const Expanded(flex: 30, child: SpeakerGrille()),
                      const SizedBox(height: 10),
                      // Four ivory station keys.
                      const SizedBox(
                        height: 58,
                        child: StationKeys(engine: _engine),
                      ),
                      const SizedBox(height: 10),
                      _PowerBar(engine: _engine),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom brass POWER bar with a green status LED.
class _PowerBar extends StatelessWidget {
  const _PowerBar({required this.engine});

  final RadioEngine engine;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: engine,
      builder: (context, _) {
        final on = engine.isOn;
        return GestureDetector(
          onTap: () async {
            HapticFeedback.mediumImpact();
            if (on) {
              await engine.powerOff();
            } else {
              await engine.powerOn();
            }
          },
          child: Container(
            height: 40,
            decoration: BoxDecoration(
              gradient: VT.brassGradient,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: VT.brassDark, width: 1.5),
              boxShadow: const [
                BoxShadow(color: Color(0x99000000), blurRadius: 6, offset: Offset(0, 3)),
              ],
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Center(
                    child: Text(
                      'POWER',
                      style: TextStyle(
                        fontFamily: VT.fontFamilyUi,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3,
                        color: Color(0xFF241505),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: on ? VT.ledGreen : const Color(0xFF1E3A26),
                      border: Border.all(color: const Color(0xFF143018), width: 1),
                      boxShadow: on
                          ? const [BoxShadow(color: VT.ledGreen, blurRadius: 10)]
                          : const [],
                    ),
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
