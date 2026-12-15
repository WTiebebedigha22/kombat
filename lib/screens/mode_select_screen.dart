import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../game/kombat_game.dart';
import '../models/arena_data.dart';
import '../models/character_data.dart';
import '../models/game_mode.dart';
import '../widgets/combat_hud.dart';
import '../widgets/hitbox_debug_overlay.dart';
import '../widgets/touch_controls.dart';

const _ink = Color(0xFF09090D);
const _panel = Color(0xFF17151C);
const _gold = Color(0xFFE7B15B);
const _muted = Color(0xFFAAA4B0);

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

  static const modes = <(GameMode, String, String, IconData)>[
    (GameMode.arcade, 'ARCADE', 'Climb the champion ladder.', Icons.emoji_events_rounded),
    (GameMode.versusCpu, 'VERSUS CPU', 'Challenge an adaptive rival.', Icons.smart_toy_rounded),
    (GameMode.localVersus, 'LOCAL VERSUS', 'Two players. One device.', Icons.people_alt_rounded),
    (GameMode.practice, 'PRACTICE', 'Learn combos and defence.', Icons.sports_martial_arts_rounded),
    (GameMode.survival, 'SURVIVAL', 'How long can you last?', Icons.favorite_rounded),
    (GameMode.timeAttack, 'TIME ATTACK', 'Win before the clock runs out.', Icons.timer_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _ink,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF201722), _ink, Color(0xFF080A10)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildBrand(),
                    const SizedBox(height: 22),
                    _buildHero(),
                    const SizedBox(height: 22),
                    _sectionTitle('MATCH SETUP', 'Choose your fighters and battleground'),
                    const SizedBox(height: 12),
                    LayoutBuilder(builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 620 ? 2 : 1;
                      final itemWidth = (constraints.maxWidth - (columns - 1) * 12) / columns;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          SizedBox(width: itemWidth, child: _selectorCard(
                            icon: Icons.shield_rounded,
                            label: 'PLAYER ONE',
                            child: _fighterDropdown(player1CharacterId, (value) => setState(() => player1CharacterId = value)),
                          )),
                          SizedBox(width: itemWidth, child: _selectorCard(
                            icon: Icons.sports_kabaddi_rounded,
                            label: 'PLAYER TWO',
                            child: _fighterDropdown(player2CharacterId, (value) => setState(() => player2CharacterId = value)),
                          )),
                          SizedBox(width: itemWidth, child: _selectorCard(
                            icon: Icons.account_tree_rounded,
                            label: 'BATTLE ARENA',
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: arenaId,
                                isExpanded: true,
                                dropdownColor: _panel,
                                style: const TextStyle(color: Colors.white, fontSize: 14),
                                items: [for (final arena in arenas) DropdownMenuItem(value: arena.id, child: Text(arena.name, overflow: TextOverflow.ellipsis))],
                                onChanged: (value) { if (value != null) setState(() => arenaId = value); },
                              ),
                            ),
                          )),
                          SizedBox(width: itemWidth, child: _selectorCard(
                            icon: Icons.psychology_alt_rounded,
                            label: 'CPU DIFFICULTY',
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<AiDifficulty>(
                                value: difficulty,
                                isExpanded: true,
                                dropdownColor: _panel,
                                style: const TextStyle(color: Colors.white, fontSize: 14),
                                items: const [
                                  DropdownMenuItem(value: AiDifficulty.novice, child: Text('Novice')),
                                  DropdownMenuItem(value: AiDifficulty.adept, child: Text('Adept')),
                                  DropdownMenuItem(value: AiDifficulty.champion, child: Text('Champion')),
                                ],
                                onChanged: (value) { if (value != null) setState(() => difficulty = value); },
                              ),
                            ),
                          )),
                        ],
                      );
                    }),
                    const SizedBox(height: 24),
                    _sectionTitle('CHOOSE YOUR FIGHT', 'Six ways to enter the arena'),
                    const SizedBox(height: 12),
                    LayoutBuilder(builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 660 ? 3 : (constraints.maxWidth >= 400 ? 2 : 1);
                      final itemWidth = (constraints.maxWidth - (columns - 1) * 12) / columns;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final mode in modes)
                            SizedBox(
                              width: itemWidth,
                              child: _ModeCard(
                                title: mode.$2,
                                subtitle: mode.$3,
                                icon: mode.$4,
                                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                                  builder: (_) => FightScreen(
                                    mode: mode.$1,
                                    difficulty: difficulty,
                                    title: mode.$2,
                                    arenaId: arenaId,
                                    player1CharacterId: player1CharacterId,
                                    player2CharacterId: player2CharacterId,
                                  ),
                                )),
                              ),
                            ),
                        ],
                      );
                    }),
                    const SizedBox(height: 18),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.sports_esports_rounded, color: _gold, size: 15),
                        SizedBox(width: 7),
                        Flexible(child: Text(
                          'Bluetooth controllers supported • Touch controls included',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: _muted, fontSize: 11, letterSpacing: .3),
                        )),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'EARLY ACCESS TEST BUILD',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF716B77), fontSize: 9, letterSpacing: 2.4, fontWeight: FontWeight.w700),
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

  Widget _buildBrand() => const Column(
    children: [
      Text('KOMBAT', textAlign: TextAlign.center, style: TextStyle(
        color: _gold, fontSize: 42, fontWeight: FontWeight.w900,
        letterSpacing: 9, height: 1.05,
      )),
      SizedBox(height: 7),
      Text('LEGENDS OF THE ANCESTORS', textAlign: TextAlign.center, style: TextStyle(
        color: Colors.white70, fontSize: 11, letterSpacing: 3.2, fontWeight: FontWeight.w600,
      )),
    ],
  );

  Widget _buildHero() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: _gold.withValues(alpha: .35)),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF3B2630), Color(0xFF19151E), Color(0xFF10131B)],
      ),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .25), blurRadius: 24, offset: const Offset(0, 12))],
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('LEGENDS RISE.', style: TextStyle(color: _gold, fontSize: 10, letterSpacing: 2.5, fontWeight: FontWeight.w800)),
        SizedBox(height: 8),
        Text('Choose your champion.', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800, height: 1.1)),
        SizedBox(height: 7),
        Text('Enter an original fighting world inspired by the stories, spirits and heroes of African traditions.', style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.45)),
      ],
    ),
  );

  Widget _sectionTitle(String title, String subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(color: _gold, fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w900)),
      const SizedBox(height: 4),
      Text(subtitle, style: const TextStyle(color: _muted, fontSize: 12)),
    ],
  );

  Widget _selectorCard({required IconData icon, required String label, required Widget child}) => Container(
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 9),
    decoration: BoxDecoration(
      color: _panel.withValues(alpha: .94),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.white.withValues(alpha: .07)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(icon, color: _gold, size: 15),
          const SizedBox(width: 7),
          Text(label, style: const TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w800)),
        ]),
        const SizedBox(height: 7),
        child,
      ],
    ),
  );

  Widget _fighterDropdown(String selected, ValueChanged<String> onChanged) => DropdownButtonHideUnderline(
    child: DropdownButton<String>(
      value: selected,
      isExpanded: true,
      dropdownColor: _panel,
      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
      items: [for (final fighter in characterRoster) DropdownMenuItem(value: fighter.id, child: Text(fighter.name, overflow: TextOverflow.ellipsis))],
      onChanged: (value) { if (value != null) onChanged(value); },
    ),
  );
}

class _ModeCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _ModeCard({required this.title, required this.subtitle, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: _panel,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF76502E).withValues(alpha: .65)),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: _gold.withValues(alpha: .12), borderRadius: BorderRadius.circular(11)),
              child: Icon(icon, color: _gold, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: _gold, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                const SizedBox(height: 5),
                Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 11, height: 1.3)),
              ],
            )),
            const Icon(Icons.chevron_right_rounded, color: Colors.white38, size: 19),
          ],
        ),
      ),
    ),
  );
}

class FightScreen extends StatelessWidget {
  final GameMode mode;
  final AiDifficulty difficulty;
  final String title;
  final String arenaId;
  final String player1CharacterId;
  final String player2CharacterId;

  const FightScreen({
    super.key,
    required this.mode,
    required this.difficulty,
    required this.title,
    required this.arenaId,
    required this.player1CharacterId,
    required this.player2CharacterId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.4)),
        backgroundColor: const Color(0xFF15131A),
        foregroundColor: Colors.white,
      ),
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
                      const Icon(Icons.sports_esports, size: 14, color: _gold),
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
