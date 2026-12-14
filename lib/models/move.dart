import '../components/fighters/fighter_state.dart';

class Move {
  final String name;
  final FighterState state;
  final double damage;
  final double startupFrames;
  final double activeFrames;
  final double recoveryFrames;
  final double range;
  final bool isSpecial;
  final double hitboxHeight;
  final double verticalOffset;
  final bool launches;
  final double meterCost;
  
  const Move({
    required this.name,
    required this.state,
    required this.damage,
    required this.startupFrames,
    required this.activeFrames,
    required this.recoveryFrames,
    required this.range,
    this.isSpecial = false,
    this.hitboxHeight = 0.85,
    this.verticalOffset = 0.9,
    this.launches = false,
    this.meterCost = 50,
  });
}