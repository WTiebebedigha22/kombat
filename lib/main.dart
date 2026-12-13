import 'package:flutter/material.dart';
import 'screens/mode_select_screen.dart';

void main() => runApp(const KomBatApp());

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