import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'services/radio_engine.dart';
import 'ui/radio_screen.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Wire up the audio_service background/lock-screen integration.
  await RadioEngine.instance.init();

  runApp(const VintageRadioApp());
}

class VintageRadioApp extends StatelessWidget {
  const VintageRadioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vintage Internet Radio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: VT.amber,
          secondary: VT.magicEye,
          surface: VT.woodDark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0D0703),
        fontFamily: VT.fontFamilyUi,
      ),
      home: AudioServiceWidget(
        child: const RadioScreen(),
      ),
    );
  }
}
