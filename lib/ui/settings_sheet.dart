import 'package:flutter/material.dart';

import '../data/stations.dart';
import '../services/radio_engine.dart';
import 'theme.dart';

/// Opens the settings bottom sheet where every stream URL of every station
/// can be edited, tested and reset.
Future<void> showSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: VT.woodDark,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (_) => const SettingsSheet(),
  );
}

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final engine = RadioEngine.instance;
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.86,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: VT.woodMid,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                border: Border(bottom: BorderSide(color: VT.brass, width: 1)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.tune, color: VT.brass, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'تنظیمات فرکانس‌ها و آدرس استریم‌ها',
                      style: TextStyle(
                        color: VT.textCream,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        fontFamily: VT.fontFamilyFa,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: VT.brass, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(14),
                itemCount: kStations.length,
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, i) =>
                    _StationEditor(engine: engine, index: i),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StationEditor extends StatelessWidget {
  const _StationEditor({required this.engine, required this.index});

  final RadioEngine engine;
  final int index;

  @override
  Widget build(BuildContext context) {
    final station = kStations[index];
    final controllers = <TextEditingController>[];
    for (final url in engine.urlsFor(index)) {
      controllers.add(TextEditingController(text: url));
    }
    if (controllers.isEmpty) {
      controllers.add(TextEditingController());
    }

    List<String> collectUrls() => controllers
        .map((c) => c.text.trim())
        .where((u) => u.startsWith('http'))
        .toList();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x1A000000),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: VT.brassDark, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                '${station.frequencyLabel} MHz',
                style: const TextStyle(
                  color: VT.amber,
                  fontSize: 12,
                  fontFamily: VT.fontFamilyDigits,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${station.name}  •  ${station.persianName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: VT.textCream,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    fontFamily: VT.fontFamilyFa,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...List.generate(controllers.length, (j) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: TextField(
                controller: controllers[j],
                maxLines: 2,
                minLines: 1,
                style: const TextStyle(
                  color: VT.textCream,
                  fontSize: 11,
                  fontFamily: VT.fontFamilyDigits,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  labelText: 'آدرس استریم ${j + 1}',
                  labelStyle: const TextStyle(
                    color: VT.textDim,
                    fontSize: 11,
                    fontFamily: VT.fontFamilyFa,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: VT.brassDark),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: VT.brass),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                ),
              ),
            );
          }),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _SettingsButton(
                label: 'تست',
                onTap: () {
                  final urls = collectUrls();
                  if (urls.isNotEmpty) {
                    Navigator.of(context).pop();
                    engine.testUrl(urls.first);
                  }
                },
              ),
              const SizedBox(width: 8),
              _SettingsButton(
                label: 'ذخیره',
                onTap: () async {
                  final urls = collectUrls();
                  await engine.saveStationUrls(index, urls);
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
              const SizedBox(width: 8),
              _SettingsButton(
                label: 'بازنشانی',
                onTap: () async {
                  await engine.resetStationUrls(index);
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SettingsButton extends StatelessWidget {
  const _SettingsButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          gradient: VT.brassGradient,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: VT.brassDark),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: VT.woodDark,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            fontFamily: VT.fontFamilyFa,
          ),
        ),
      ),
    );
  }
}
