import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/stations.dart';
import '../../services/radio_engine.dart';
import '../theme.dart';

/// Settings sheet opened from the gear icon: edit, test and reset the
/// fallback URL chain of every station.
class SettingsSheet extends StatefulWidget {
  const SettingsSheet({super.key});

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  final RadioEngine _engine = RadioEngine.instance;
  final Map<int, TextEditingController> _controllers = {};

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(int index) {
    return _controllers.putIfAbsent(index, () {
      final urls = _engine.urlsFor(index).join('\n');
      return TextEditingController(text: urls);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [VT.roomDark, VT.roomDeep],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          border: Border(top: BorderSide(color: VT.brass, width: 2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 14),
            Row(
              children: [
                const SizedBox(width: 18),
                const Icon(Icons.settings, color: VT.brass, size: 20),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'STATION SETTINGS',
                    style: TextStyle(
                      fontFamily: VT.fontFamilyUi,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      color: VT.textCream,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: VT.textDim),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                itemCount: kStations.length,
                itemBuilder: (context, i) => _stationCard(i),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stationCard(int index) {
    final st = kStations[index];
    final controller = _controllerFor(index);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E130A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: VT.brassDark, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${st.name}  •  ${st.frequencyLabel} MHz',
            style: const TextStyle(
              fontFamily: VT.fontFamilyUi,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
              color: VT.amber,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            maxLines: null,
            minLines: 3,
            style: const TextStyle(
              fontSize: 11.5,
              color: VT.textCream,
              fontFamily: VT.fontFamilyUi,
            ),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: const Color(0xFF120B06),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: VT.brassDark),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: VT.brassDark),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: VT.brass),
              ),
              contentPadding: const EdgeInsets.all(10),
              hintMaxLines: 2,
              hintText: 'One stream URL per line (tried top to bottom)',
              hintStyle: const TextStyle(color: VT.textDim, fontSize: 11),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _sheetButton(
                'TEST',
                Icons.play_arrow,
                VT.magicEye,
                () async {
                  HapticFeedback.selectionClick();
                  final urls = _parseUrls(controller.text);
                  if (urls.isEmpty) return;
                  await _engine.testUrl(urls.first);
                  if (mounted) Navigator.of(context).pop();
                },
              ),
              const SizedBox(width: 8),
              _sheetButton(
                'SAVE',
                Icons.save,
                VT.amber,
                () async {
                  HapticFeedback.selectionClick();
                  await _engine.saveStationUrls(index, _parseUrls(controller.text));
                  if (mounted) Navigator.of(context).pop();
                },
              ),
              const SizedBox(width: 8),
              _sheetButton(
                'RESET',
                Icons.restart_alt,
                VT.textDim,
                () async {
                  HapticFeedback.selectionClick();
                  await _engine.resetStationUrls(index);
                  _controllers.remove(index)?.dispose();
                  _controllers.remove(index);
                  setState(() {});
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<String> _parseUrls(String raw) => raw
      .split(RegExp(r'[\n,]'))
      .map((s) => s.trim())
      .where((s) => s.startsWith('http'))
      .toList();

  Widget _sheetButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF2A1B0E),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.5), width: 1),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: VT.fontFamilyUi,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
