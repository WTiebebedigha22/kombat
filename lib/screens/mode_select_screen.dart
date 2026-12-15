import 'package:flutter/material.dart';
import '../game/kombat_game.dart';
import '../models/game_mode.dart';
import '../models/arena_data.dart';
import '../models/character_data.dart';
import 'package:flame/game.dart';
import '../widgets/combat_hud.dart';
import '../widgets/touch_controls.dart';
import '../widgets/hitbox_debug_overlay.dart';

class ModeSelectScreen extends StatefulWidget {
  const ModeSelectScreen({super.key});
  @override
  State<ModeSelectScreen> createState() => _ModeSelectScreenState();
}

class _ModeSelectScreenState extends State<ModeSelectScreen> {
  AiDifficulty difficulty = AiDifficulty.adept;
  String arenaId = arenas.first.id;
  String player1CharacterId = 'horus';
  String player2CharacterId = 'anubis';

  static const modes = <(GameMode, String, String)>[
    (GameMode.arcade, 'ARCADE', 'Fight through a mythic champion ladder.'),
    (GameMode.versusCpu, 'VERSUS CPU', 'Challenge an adaptive computer opponent.'),
    (GameMode.localVersus, 'LOCAL VERSUS', 'Two players, one device and shared controls.'),
    (GameMode.practice, 'PRACTICE', 'Train combos, spacing and defence.'),
    (GameMode.survival, 'SURVIVAL', 'Face an endless sequence of challengers.'),
    (GameMode.timeAttack, 'TIME ATTACK', 'Defeat your opponent before time runs out.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF09090D),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('KOMBAT', textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, letterSpacing: 8, color: Color(0xFFE7B15B))),
                  const SizedBox(height: 8),
                  const Text('LEGENDS OF THE ANCESTORS', textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, letterSpacing: 4, color: Colors.white70)),
                  const SizedBox(height: 12),
                  const Text('BLUETOOTH GAMEPADS SUPPORTED  •  PAIR IN DEVICE SETTINGS', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, letterSpacing: 1.4, color: Colors.white54)),
                  const SizedBox(height: 24),
                  Row(children: [
                    const Expanded(child: Text('CPU DIFFICULTY', style: TextStyle(color: Colors.white70, letterSpacing: 2))),
                    DropdownButton<AiDifficulty>(
                      value: difficulty,
                      dropdownColor: const Color(0xFF1A1920),
                      style: const TextStyle(color: Colors.white),
                      items: const [
                        DropdownMenuItem(value: AiDifficulty.novice, child: Text('Novice')),
                        DropdownMenuItem(value: AiDifficulty.adept, child: Text('Adept')),
                        DropdownMenuItem(value: AiDifficulty.champion, child: Text('Champion')),
                      ],
                      onChanged: (value) { if (value != null) setState(() => difficulty = value); },
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    const Expanded(child: Text('BATTLE ARENA', style: TextStyle(color: Colors.white70, letterSpacing: 2))),
                    DropdownButton<String>(
                      value: arenaId,
                      dropdownColor: const Color(0xFF1A1920),
                      style: const TextStyle(color: Colors.white),
                      items: [for (final arena in arenas) DropdownMenuItem(value: arena.id, child: Text(arena.name))],
                      onChanged: (value) { if (value != null) setState(() => arenaId = value); },
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    const Expanded(child: Text('PLAYER 1', style: TextStyle(color: Colors.white70, letterSpacing: 2))),
                    DropdownButton<String>(
                      value: player1CharacterId,
                      dropdownColor: const Color(0xFF1A1920),
                      style: const TextStyle(color: Colors.white),
                      items: [for (final fighter in characterRoster) DropdownMenuItem(value: fighter.id, child: Text(fighter.name))],
                      onChanged: (value) { if (value != null) setState(() => player1CharacterId = value); },
                    ),
                  ]),
                  Row(children: [
                    const Expanded(child: Text('PLAYER 2', style: TextStyle(color: Colors.white70, letterSpacing: 2))),
                    DropdownButton<String>(
                      value: player2CharacterId,
                      dropdownColor: const Color(0xFF1A1920),
                      style: const TextStyle(color: Colors.white),
                      items: [for (final fighter in characterRoster) DropdownMenuItem(value: fighter.id, child: Text(fighter.name))],
                      onChanged: (value) { if (value != null) setState(() => player2CharacterId = value); },
                    ),
                  ]),
                  const SizedBox(height: 12),
                  for (final mode in modes)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          alignment: Alignment.centerLeft,
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                          side: const BorderSide(color: Color(0xFF76502E)),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => FightScreen(mode: mode.$1, difficulty: difficulty, title: mode.$2, arenaId: arenaId, player1CharacterId: player1CharacterId, player2CharacterId: player2CharacterId),
                        )),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(mode.$2, style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2, color: Color(0xFFE7B15B))),
                          const SizedBox(height: 3),
                          Text(mode.$3, style: const TextStyle(fontSize: 12, color: Colors.white70)),
                        ]),
                      ),
                    ),
                ],
              ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FightScreen extends StatelessWidget {
  final GameMode mode;
  final AiDifficulty difficulty;
  final String title;
  final String arenaId;
  final String player1CharacterId;
  final String player2CharacterId;
  const FightScreen({super.key, required this.mode, required this.difficulty, required this.title, required this.arenaId, required this.player1CharacterId, required this.player2CharacterId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text(title), backgroundColor: const Color(0xFF15131A)),
      body: Builder(builder: (context) {
        final game = KombatGame(
          mode: mode,
          difficulty: difficulty,
          arenaId: arenaId,
          player1CharacterId: player1CharacterId,
          player2CharacterId: player2CharacterId,
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            GameWidget(game: game),
            Positioned.fill(child: HitboxDebugOverlay(game: game)),
            Positioned(
              top: 58,
              left: 12,
              child: ValueListenableBuilder<String>(
                valueListenable: game.gamepadStatus,
                builder: (context, status, _) => DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xCC111018),
                    border: Border.all(color: const Color(0xFF76502E)),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.sports_esports, size: 14, color: Color(0xFFE7B15B)),
                      const SizedBox(width: 6),
                      Text(status, style: const TextStyle(fontSize: 10, letterSpacing: 1, color: Colors.white70)),
                    ]),
                  ),
                ),
              ),
            ),
            CombatHud(game: game),
            Positioned(left: 0, right: 0, bottom: 0, child: TouchControls(game: game)),
          ],
        );
      }),
    );
  }
}
