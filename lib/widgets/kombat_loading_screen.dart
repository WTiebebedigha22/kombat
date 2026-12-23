import 'package:flutter/material.dart';

class KombatLoadingScreen extends StatelessWidget {
  const KombatLoadingScreen({super.key, this.status = 'PREPARING ARENA', this.progress});
  final String status;
  final double? progress;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(gradient: RadialGradient(colors: [Color(0xFF351923), Color(0xFF160E14), Color(0xFF07070A)])),
    child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 360), child: Padding(
      padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.local_fire_department_rounded, color: Color(0xFFE7B15B), size: 42),
        const SizedBox(height: 8),
        const Text('KOMBAT', style: TextStyle(color: Color(0xFFE7B15B), fontSize: 38, fontWeight: FontWeight.w900, letterSpacing: 8, shadows: [Shadow(color: Color(0xFFB9232D), blurRadius: 18)])),
        const SizedBox(height: 22),
        ClipRRect(borderRadius: BorderRadius.circular(2), child: LinearProgressIndicator(minHeight: 5, backgroundColor: const Color(0xFF3A2930), value: progress, valueColor: const AlwaysStoppedAnimation(Color(0xFFE7B15B)))),
        const SizedBox(height: 10),
        Text(status, style: const TextStyle(color: Colors.white70, fontSize: 9, letterSpacing: 2, fontWeight: FontWeight.w800)),
      ]),
    ))),
  );
}
