import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/mode_select_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
    title: 'KomBat',
    theme: ThemeData.dark(useMaterial3: true).copyWith(
      scaffoldBackgroundColor: const Color(0xFF09090D),
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE7B15B), brightness: Brightness.dark),
    ),
    home: const ModeSelectScreen(),
    debugShowCheckedModeBanner: false,
  );
}
