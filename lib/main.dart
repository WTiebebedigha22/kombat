import 'package:flame_3d/graphics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/mode_select_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    // flame_3d uses the browser's WebGPU backend on web. This must be
    // initialized before any Flame 3D game is mounted.
    await GpuBackend.initialize();
  }

  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(const KomBatApp());
}

class KomBatApp extends StatelessWidget {
  const KomBatApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'KomBat: Legends of the Ancestors',
        theme: ThemeData.dark(useMaterial3: true).copyWith(
          scaffoldBackgroundColor: const Color(0xFF09070A),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFB9232D),
            secondary: const Color(0xFFE7B15B),
            brightness: Brightness.dark,
          ),
        ),
        home: const ModeSelectScreen(),
        debugShowCheckedModeBanner: false,
      );
}
