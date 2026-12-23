import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../game/kombat_game.dart';
import '../models/arena_data.dart';
import '../models/character_data.dart';
import '../models/game_mode.dart';
import '../models/story_campaign.dart';
import '../models/boss_challenge.dart';
import '../game/story_progress_store.dart';
import '../game/tournament_progress_store.dart';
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
  late Future<StoryProgress?> _storyProgressFuture;
  late Future<TournamentProgress?> _tournamentProgressFuture;
  late Future<BossChallengeProgress?> _bossProgressFuture;

  @override
  void initState() {
    super.initState();
    _storyProgressFuture = StoryProgressStore().load();
    _tournamentProgressFuture = TournamentProgressStore().load();
    _bossProgressFuture = BossChallengeProgressStore().load();
  }

  static const modes = <(GameMode, String, String, IconData)>[
    (GameMode.story, 'STORY MODE', 'Uncover the Shattered Crown across an eight-chapter campaign.', Icons.auto_stories_rounded),
    (GameMode.arcade, 'ARCADE', 'Climb the champion ladder.', Icons.emoji_events_rounded),
    (GameMode.tournament, 'TOURNAMENT', 'Enter an 8- or 16-fighter knockout bracket.', Icons.military_tech_rounded),
    (GameMode.bossChallenge, 'BOSS CHALLENGE', 'Face five empowered guardians. Each victory brings a harder boss.', Icons.whatshot_rounded),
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
            colors: [Color(0xFF2B1018), Color(0xFF100C12), _ink, Color(0xFF050609)],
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
                    const SizedBox(height: 12),
                    _continueCampaignCard(),
                    _continueTournamentCard(),
                    _continueBossChallengeCard(),
                    const SizedBox(height: 18),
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
                            child: _fighterSelector('PLAYER ONE', player1CharacterId, (value) => setState(() => player1CharacterId = value)),
                          )),
                          SizedBox(width: itemWidth, child: _selectorCard(
                            icon: Icons.sports_kabaddi_rounded,
                            label: 'PLAYER TWO',
                            child: _fighterSelector('PLAYER TWO', player2CharacterId, (value) => setState(() => player2CharacterId = value)),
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
                    _sectionTitle('CHOOSE YOUR FIGHT', 'Eight ways to enter the arena'),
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
                                onTap: mode.$1 == GameMode.story
                                    ? _showStoryBrief
                                    : mode.$1 == GameMode.tournament
                                    ? _showTournamentSetup
                                    : mode.$1 == GameMode.bossChallenge
                                    ? _startBossChallenge
                                    : () => Navigator.of(context).push(MaterialPageRoute(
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


  Widget _continueCampaignCard() => FutureBuilder<StoryProgress?>(
    future: _storyProgressFuture,
    builder: (context, snapshot) {
      final progress = snapshot.data;
      if (snapshot.connectionState != ConnectionState.done ||
          progress == null || progress.failed || progress.completed) {
        return const SizedBox.shrink();
      }
      final protagonist = characterRoster.firstWhere(
        (fighter) => fighter.id == progress.protagonistId,
        orElse: () => characterRoster.first,
      );
      final chapters = StoryCampaign.chaptersFor(progress.protagonistId);
      final next = progress.nextChapterIndex.clamp(0, chapters.length - 1);
      return Card(
        color: _panel,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: _gold.withValues(alpha: .55)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(Icons.bookmark_added_rounded, color: _gold, size: 25),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('RESUME YOUR CAMPAIGN',
                      style: TextStyle(color: _gold, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 3),
                    Text('${protagonist.name}  •  Chapter ${next + 1} of ${chapters.length}',
                      style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _ink),
                onPressed: _continueStory,
                child: const Text('CONTINUE'),
              ),
            ],
          ),
        ),
      );
    },
  );

  Future<void> _continueStory() async {
    final progress = await StoryProgressStore().load();
    if (!mounted || progress == null || progress.failed || progress.completed) return;
    final chapters = StoryCampaign.chaptersFor(progress.protagonistId);
    if (progress.nextChapterIndex >= chapters.length) return;
    final savedDifficulty = AiDifficulty.values.firstWhere(
      (value) => value.name == progress.difficulty,
      orElse: () => AiDifficulty.adept,
    );
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => FightScreen(
        mode: GameMode.story,
        difficulty: savedDifficulty,
        title: 'STORY • ${StoryCampaign.title}',
        arenaId: progress.arenaId,
        player1CharacterId: progress.protagonistId,
        player2CharacterId: 'anubis',
        storyStartIndex: progress.nextChapterIndex,
      ),
    ));
    if (mounted) setState(() { _storyProgressFuture = StoryProgressStore().load(); });
  }


  Widget _continueTournamentCard() => FutureBuilder<TournamentProgress?>(
    future: _tournamentProgressFuture,
    builder: (context, snapshot) {
      final progress = snapshot.data;
      if (snapshot.connectionState != ConnectionState.done ||
          progress == null || progress.failed || progress.completed) {
        return const SizedBox.shrink();
      }
      final fighter = characterRoster.firstWhere(
        (item) => item.id == progress.championId,
        orElse: () => characterRoster.first,
      );
      return Card(
        color: _panel,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: _gold.withValues(alpha: .35)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              const Icon(Icons.military_tech_rounded, color: _gold, size: 25),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('RESUME TOURNAMENT', style: TextStyle(
                    color: _gold, fontWeight: FontWeight.w900, letterSpacing: 1,
                  )),
                  const SizedBox(height: 3),
                  Text('${fighter.name}  •  ${TournamentBracket.roundName(progress.size, progress.nextMatchIndex)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              )),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _ink),
                onPressed: _continueTournament,
                child: const Text('CONTINUE'),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _continueBossChallengeCard() => FutureBuilder<BossChallengeProgress?>(
    future: _bossProgressFuture,
    builder: (context, snapshot) {
      final progress = snapshot.data;
      if (snapshot.connectionState != ConnectionState.done ||
          progress == null || progress.failed || progress.completed) {
        return const SizedBox.shrink();
      }
      final fighter = characterRoster.firstWhere(
        (item) => item.id == progress.championId,
        orElse: () => characterRoster.first,
      );
      final boss = BossChallenge.encounterAt(progress.nextBossIndex);
      return Card(
        color: _panel,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: _gold.withValues(alpha: .5)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            const Icon(Icons.whatshot_rounded, color: _gold, size: 25),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('RESUME BOSS CHALLENGE', style: TextStyle(
                color: _gold, fontWeight: FontWeight.w900, letterSpacing: 1,
              )),
              const SizedBox(height: 3),
              Text('${fighter.name} • ${boss.title}',
                style: const TextStyle(color: Colors.white70, fontSize: 11)),
            ])),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _ink),
              onPressed: _continueBossChallenge,
              child: const Text('CONTINUE'),
            ),
          ]),
        ),
      );
    },
  );

  Future<void> _startBossChallenge() async {
    await BossChallengeProgressStore().clear();
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => FightScreen(
        mode: GameMode.bossChallenge,
        difficulty: difficulty,
        title: 'BOSS CHALLENGE • FIVE GUARDIANS',
        arenaId: arenaId,
        player1CharacterId: player1CharacterId,
        player2CharacterId: BossChallenge.opponentIds.first,
      ),
    ));
    if (mounted) setState(() {
      _bossProgressFuture = BossChallengeProgressStore().load();
    });
  }

  Future<void> _continueBossChallenge() async {
    final progress = await BossChallengeProgressStore().load();
    if (!mounted || progress == null || progress.failed || progress.completed) return;
    final savedDifficulty = AiDifficulty.values.firstWhere(
      (value) => value.name == progress.difficulty,
      orElse: () => AiDifficulty.adept,
    );
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => FightScreen(
        mode: GameMode.bossChallenge,
        difficulty: savedDifficulty,
        title: 'BOSS CHALLENGE • FIVE GUARDIANS',
        arenaId: progress.arenaId,
        player1CharacterId: progress.championId,
        player2CharacterId: BossChallenge.opponentIds[progress.nextBossIndex],
        bossStartIndex: progress.nextBossIndex,
      ),
    ));
    if (mounted) setState(() {
      _bossProgressFuture = BossChallengeProgressStore().load();
    });
  }

  Future<void> _showTournamentSetup() async {
    final size = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _panel,
        title: const Text('CHOOSE TOURNAMENT SIZE', style: TextStyle(
          color: _gold, fontWeight: FontWeight.w900, letterSpacing: 1,
        )),
        content: const Text(
          'Choose your bracket. Every match is a knockout; one loss ends the run.',
          style: TextStyle(color: Colors.white70, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, null),
            child: const Text('BACK', style: TextStyle(color: _muted)),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(dialogContext, 8),
            child: const Text('8 FIGHTERS'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _ink),
            onPressed: () => Navigator.pop(dialogContext, 16),
            child: const Text('16 FIGHTERS'),
          ),
        ],
      ),
    );
    if (size == null || !mounted) return;
    await TournamentProgressStore().clear();
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => FightScreen(
        mode: GameMode.tournament,
        difficulty: difficulty,
        title: 'TOURNAMENT • $size FIGHTERS',
        arenaId: arenaId,
        player1CharacterId: player1CharacterId,
        player2CharacterId: player2CharacterId,
        tournamentSize: size,
      ),
    ));
    if (mounted) setState(() {
      _tournamentProgressFuture = TournamentProgressStore().load();
    });
  }

  Future<void> _continueTournament() async {
    final progress = await TournamentProgressStore().load();
    if (!mounted || progress == null || progress.failed || progress.completed) return;
    final savedDifficulty = AiDifficulty.values.firstWhere(
      (value) => value.name == progress.difficulty,
      orElse: () => AiDifficulty.adept,
    );
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => FightScreen(
        mode: GameMode.tournament,
        difficulty: savedDifficulty,
        title: 'TOURNAMENT • ${progress.size} FIGHTERS',
        arenaId: progress.arenaId,
        player1CharacterId: progress.championId,
        player2CharacterId: 'anubis',
        tournamentSize: progress.size,
        tournamentStartIndex: progress.nextMatchIndex,
      ),
    ));
    if (mounted) setState(() {
      _tournamentProgressFuture = TournamentProgressStore().load();
    });
  }

  Future<void> _showStoryBrief() async {
    final protagonist = characterRoster.firstWhere(
      (fighter) => fighter.id == player1CharacterId,
      orElse: () => characterRoster.first,
    );
    final chapters = StoryCampaign.chaptersFor(player1CharacterId);
    final begin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _panel,
        title: const Text(
          'THE SHATTERED CROWN',
          style: TextStyle(color: _gold, fontWeight: FontWeight.w900, letterSpacing: 1.2),
        ),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('CHOSEN CHAMPION  •  ${protagonist.name}',
                    style: const TextStyle(color: _gold, fontSize: 11, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Text(StoryCampaign.synopsis,
                    style: const TextStyle(color: Colors.white70, height: 1.5)),
                const SizedBox(height: 18),
                const Text('CAMPAIGN CHAPTERS',
                    style: TextStyle(color: _gold, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                for (final chapter in chapters)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 25,
                          child: Text(chapter.number.toString().padLeft(2, '0'),
                              style: const TextStyle(color: _gold, fontWeight: FontWeight.w900)),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(chapter.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                              Text('${chapter.setting}  •  vs ${StoryCampaign.opponentName(chapter.opponentId)}',
                                  style: const TextStyle(color: _muted, fontSize: 11)),
                              Text(chapter.narration,
                                  style: const TextStyle(color: Colors.white60, fontSize: 11, height: 1.35)),
                              const SizedBox(height: 5),
                              Text('“${chapter.rivalDialogue}”',
                                  style: const TextStyle(color: Color(0xFFE7B15B), fontSize: 11, height: 1.35, fontStyle: FontStyle.italic)),
                              Text('ON VICTORY  •  ${chapter.victoryLine}',
                                  style: const TextStyle(color: Colors.white38, fontSize: 10, height: 1.3)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 6),
                const Text('Win each chapter to advance. Losing a match ends the current run.',
                    style: TextStyle(color: _muted, fontSize: 11, fontStyle: FontStyle.italic)),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('BACK', style: TextStyle(color: _muted))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _ink),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('BEGIN CAMPAIGN', style: TextStyle(fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
    if (begin == true && mounted) {
      await StoryProgressStore().clear();
      setState(() { _storyProgressFuture = StoryProgressStore().load(); });
      await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => FightScreen(
          mode: GameMode.story,
          difficulty: difficulty,
          title: 'STORY • ${StoryCampaign.title}',
          arenaId: arenaId,
          player1CharacterId: player1CharacterId,
          player2CharacterId: player2CharacterId,
        ),
      ));
      if (mounted) setState(() { _storyProgressFuture = StoryProgressStore().load(); });
    }
  }

  Widget _buildBrand() => Column(
    children: [
      Container(width: 54, height: 54,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(colors: [Color(0xFFE7B15B), Color(0xFF8C2029)]),
          boxShadow: [BoxShadow(color: const Color(0xFFB9232D).withValues(alpha: .35), blurRadius: 24, spreadRadius: 2)],
          border: Border.all(color: const Color(0xFFFFD98A), width: 1.2),
        ),
        child: const Icon(Icons.local_fire_department_rounded, color: Color(0xFF160B0D), size: 31),
      ),
      const SizedBox(height: 10),
      const Text('KOMBAT', textAlign: TextAlign.center, style: TextStyle(
        color: _gold, fontSize: 43, fontWeight: FontWeight.w900, letterSpacing: 10, height: 1.0,
        shadows: [Shadow(color: Color(0xFFB9232D), blurRadius: 20)],
      )),
      const SizedBox(height: 7),
      const Text('LEGENDS OF THE ANCESTORS', textAlign: TextAlign.center, style: TextStyle(
        color: Colors.white70, fontSize: 10, letterSpacing: 3.5, fontWeight: FontWeight.w700,
      )),
      const SizedBox(height: 13),
      Container(width: 150, height: 1, decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Colors.transparent, _gold, Colors.transparent]),
      )),
    ],
  );

  Widget _buildHero() => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: _gold.withValues(alpha: .48)),
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFF4A1720), Color(0xFF211018), Color(0xFF100D12)]),
      boxShadow: [BoxShadow(color: const Color(0xFF9D1E2B).withValues(alpha: .18), blurRadius: 28, offset: const Offset(0, 12))],
    ),
    child: Row(children: [
      Container(width: 5, height: 104, decoration: BoxDecoration(
        color: const Color(0xFFE7B15B), borderRadius: BorderRadius.circular(5),
        boxShadow: [BoxShadow(color: _gold.withValues(alpha: .45), blurRadius: 12)],
      )),
      const SizedBox(width: 16),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('THE ANCESTORS AWAKEN', style: TextStyle(color: _gold, fontSize: 10, letterSpacing: 2.4, fontWeight: FontWeight.w900)),
        SizedBox(height: 9),
        Text('CHOOSE YOUR\\nCHAMPION.', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, height: 1.0, letterSpacing: .8)),
        SizedBox(height: 9),
        Text('A mythic combat saga. One arena. No surrender.', style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4)),
      ])),
      const SizedBox(width: 8),
      const Icon(Icons.shield_moon_rounded, size: 58, color: Color(0x66E7B15B)),
    ]),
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

  Widget _fighterSelector(String playerLabel, String selected, ValueChanged<String> onChanged) {
  final fighter = characterRoster.firstWhere((item) => item.id == selected, orElse: () => characterRoster.first);
  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Expanded(child: Text(fighter.name.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFFFD36A), fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: 1.1))), Text('${characterRoster.indexOf(fighter) + 1}/${characterRoster.length}', style: const TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.w800))]),
    const SizedBox(height: 4),
    Text(fighter.culture.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54, fontSize: 9, letterSpacing: 1.2)),
    const SizedBox(height: 12),
    SizedBox(height: 116, child: ListView.separated(scrollDirection: Axis.horizontal, physics: const BouncingScrollPhysics(), itemCount: characterRoster.length, separatorBuilder: (_, __) => const SizedBox(width: 8), itemBuilder: (context, index) {
      final item = characterRoster[index]; final active = item.id == selected;
      return Semantics(button: true, selected: active, label: '${item.name}, ${item.culture}', child: Material(color: Colors.transparent, child: InkWell(onTap: () => onChanged(item.id), borderRadius: BorderRadius.circular(8), child: AnimatedContainer(duration: const Duration(milliseconds: 180), width: 82, padding: const EdgeInsets.fromLTRB(5, 7, 5, 6), decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: active ? const [Color(0xFF76501F), Color(0xFF302018)] : const [Color(0xFF29232B), Color(0xFF151219)]), border: Border.all(color: active ? const Color(0xFFFFD36A) : Colors.white12, width: active ? 2 : 1), boxShadow: active ? [BoxShadow(color: const Color(0xFFFFC34D).withValues(alpha: .22), blurRadius: 12)] : const []), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Expanded(child: Stack(alignment: Alignment.center, children: [Container(width: 54, height: 54, decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF0D0B10), border: Border.all(color: active ? const Color(0xFFFFD36A) : Colors.white24)), child: item.portraitPath.isNotEmpty ? ClipOval(child: Image.asset(item.portraitPath, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _fighterInitial(item))) : _fighterInitial(item)), if (active) const Positioned(right: 0, bottom: 0, child: Icon(Icons.check_circle, color: Color(0xFFFFD36A), size: 16))] )),
        const SizedBox(height: 5), Text(item.name.toUpperCase(), maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: TextStyle(color: active ? const Color(0xFFFFD36A) : Colors.white70, fontSize: 9, height: 1.05, fontWeight: FontWeight.w900)),
      ])))));
    })),
    const SizedBox(height: 10),
    Text(fighter.specialMoveName.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _gold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
    const SizedBox(height: 3),
    Text(fighter.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white60, fontSize: 10, height: 1.25)),
  ]);
}

}

Widget _fighterInitial(CharacterData fighter) => Center(child: Text(fighter.name.characters.first.toUpperCase(), style: const TextStyle(color: Color(0xFFFFD36A), fontSize: 25, fontWeight: FontWeight.w900)));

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
      borderRadius: BorderRadius.circular(8),
      child: Ink(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight,
            colors: [Color(0xFF26141A), Color(0xFF151218), Color(0xFF111016)]),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF8E5D3C).withValues(alpha: .58)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .24), blurRadius: 12, offset: const Offset(0, 6))],
        ),
        child: Row(children: [
            Container(width: 4, height: 54, decoration: BoxDecoration(
              color: const Color(0xFFB9232D), borderRadius: BorderRadius.circular(4),
            )),
            const SizedBox(width: 10),
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [_gold.withValues(alpha: .22), const Color(0xFFB9232D).withValues(alpha: .12)]),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _gold.withValues(alpha: .22)),
              ),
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
  final int storyStartIndex;
  final int tournamentSize;
  final int tournamentStartIndex;
  final int bossStartIndex;

  const FightScreen({
    super.key,
    required this.mode,
    required this.difficulty,
    required this.title,
    required this.arenaId,
    required this.player1CharacterId,
    required this.player2CharacterId,
    this.storyStartIndex = 0,
    this.tournamentSize = 8,
    this.tournamentStartIndex = 0,
    this.bossStartIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Builder(builder: (context) {
        final game = KombatGame(
          mode: mode,
          difficulty: difficulty,
          arenaId: arenaId,
          player1CharacterId: player1CharacterId,
          player2CharacterId: player2CharacterId,
          storyStartIndex: storyStartIndex,
          tournamentSize: tournamentSize,
          tournamentStartIndex: tournamentStartIndex,
          bossStartIndex: bossStartIndex,
        );
        return Stack(
          fit: StackFit.expand,
          children: [
            GameWidget(
              game: game,
              backgroundBuilder: (_) => const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF1B0B10), Color(0xFF08070A)],
                  ),
                ),
              ),
              loadingBuilder: (_) => const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Color(0xFFE7B15B)),
                    SizedBox(height: 14),
                    Text('PREPARING THE ARENA', style: TextStyle(
                      color: Color(0xFFE7B15B), fontWeight: FontWeight.w900,
                      letterSpacing: 2, decoration: TextDecoration.none,
                    )),
                  ],
                ),
              ),
              errorBuilder: (_, error) => Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 560),
                  margin: const EdgeInsets.all(24),
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: const Color(0xFF171116),
                    border: Border.all(color: const Color(0xFFB9232D)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('ARENA INITIALIZATION FAILED', textAlign: TextAlign.center,
                        style: TextStyle(color: Color(0xFFE7B15B), fontWeight: FontWeight.w900,
                          letterSpacing: 1.5, decoration: TextDecoration.none)),
                      const SizedBox(height: 12),
                      SelectableText(error.toString(), textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70, fontSize: 12,
                          decoration: TextDecoration.none)),
                      const SizedBox(height: 18),
                      FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('RETURN TO MENU'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 4,
              left: 8,
              child: SafeArea(
                child: IconButton(
                  tooltip: 'Return to menu',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xCC171116),
                    side: const BorderSide(color: Color(0x66E7B15B)),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 64,
              child: SafeArea(
                child: Text(title, style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w900,
                  letterSpacing: 1.8, fontSize: 13,
                )),
              ),
            ),
            Positioned.fill(child: HitboxDebugOverlay(game: game)),
            Positioned(
              top: 54,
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

            if (mode == GameMode.tournament)
              Positioned(
                top: 94,
                left: 12,
                child: ValueListenableBuilder<String>(
                  valueListenable: game.tournamentRoundLabel,
                  builder: (context, label, _) => DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xE6111018),
                      border: Border.all(color: _gold),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                      child: Text(label, style: const TextStyle(
                        color: _gold, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.5,
                      )),
                    ),
                  ),
                ),
              ),
            if (mode == GameMode.tournament)
              ValueListenableBuilder<String?>(
                valueListenable: game.tournamentResult,
                builder: (context, result, _) {
                  if (result == null) return const SizedBox.shrink();
                  final champion = result == 'CHAMPION';
                  return Positioned.fill(
                    child: ColoredBox(
                      color: const Color(0xF209090D),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(champion ? Icons.emoji_events_rounded : Icons.shield_outlined,
                                color: _gold, size: 58),
                              const SizedBox(height: 18),
                              Text(champion ? 'TOURNAMENT CHAMPION' : 'TOURNAMENT ELIMINATED',
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: _gold, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                              const SizedBox(height: 12),
                              Text(champion
                                  ? '${characterRoster.firstWhere((fighter) => fighter.id == player1CharacterId).name} has conquered the ${tournamentSize}-fighter bracket.'
                                  : 'The knockout run has ended. Return to the menu and enter a new tournament.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white70, height: 1.6)),
                              const SizedBox(height: 24),
                              FilledButton(
                                style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _ink),
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('RETURN TO MAIN MENU'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            if (mode == GameMode.bossChallenge)
              Positioned(
                top: 92, left: 12,
                child: ValueListenableBuilder<String>(
                  valueListenable: game.bossRoundLabel,
                  builder: (context, label, _) => DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xE6111018),
                      border: Border.all(color: _gold, width: 1.4),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                      child: Text(label, style: const TextStyle(
                        color: _gold, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.1,
                      )),
                    ),
                  ),
                ),
              ),
            if (mode == GameMode.bossChallenge)
              ValueListenableBuilder<String?>(
                valueListenable: game.bossResult,
                builder: (context, result, _) {
                  if (result == null) return const SizedBox.shrink();
                  final champion = result == 'CHAMPION';
                  return Positioned.fill(
                    child: ColoredBox(
                      color: const Color(0xF209090D),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            Icon(champion ? Icons.workspace_premium_rounded : Icons.shield_outlined,
                              color: _gold, size: 60),
                            const SizedBox(height: 18),
                            Text(champion ? 'GUARDIANS CONQUERED' : 'CHALLENGE ENDED',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: _gold, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
                            const SizedBox(height: 12),
                            Text(champion
                                ? '${characterRoster.firstWhere((fighter) => fighter.id == player1CharacterId).name} has defeated all five guardians.'
                                : 'The guardian has prevailed. Return to the arena menu to begin a fresh challenge.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white70, height: 1.6)),
                            const SizedBox(height: 24),
                            FilledButton(
                              style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _ink),
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('RETURN TO MAIN MENU'),
                            ),
                          ]),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ValueListenableBuilder<StoryChapter?>(
              valueListenable: game.storyChapterIntro,
              builder: (context, chapter, _) {
                if (chapter == null) return const SizedBox.shrink();
                return Positioned.fill(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.easeOutCubic,
                    builder: (context, opacity, child) =>
                        Opacity(opacity: opacity, child: child),
                    child: ColoredBox(
                      color: const Color(0xF209090D),
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(26),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 560),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.auto_awesome_rounded, color: _gold, size: 42),
                                const SizedBox(height: 14),
                                Text('CHAPTER ${chapter.number.toString().padLeft(2, '0')}',
                                  style: const TextStyle(color: _gold, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 3)),
                                const SizedBox(height: 10),
                                Text(chapter.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
                                const SizedBox(height: 7),
                                Text(chapter.setting.toUpperCase(),
                                  style: const TextStyle(color: _gold, fontSize: 10, letterSpacing: 2)),
                                const SizedBox(height: 20),
                                Text(chapter.narration,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.6)),
                                const SizedBox(height: 18),
                                Text('“${chapter.rivalDialogue}”',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Color(0xFFE7B15B), fontSize: 14, height: 1.5, fontStyle: FontStyle.italic)),
                                const SizedBox(height: 26),
                                FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: _gold,
                                    foregroundColor: _ink,
                                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                                  ),
                                  onPressed: game.continueStoryChapterIntro,
                                  icon: const Icon(Icons.play_arrow_rounded),
                                  label: const Text('ENTER THE ARENA', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            ValueListenableBuilder<StoryChapter?>(
              valueListenable: game.storyChapterVictory,
              builder: (context, chapter, _) {
                if (chapter == null) return const SizedBox.shrink();
                return Positioned.fill(
                  child: ColoredBox(
                    color: const Color(0xF209090D),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.emoji_events_rounded, color: _gold, size: 54),
                              const SizedBox(height: 16),
                              Text('CHAPTER ${chapter.number.toString().padLeft(2, '0')} COMPLETE',
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: _gold, fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                              const SizedBox(height: 16),
                              Text(chapter.victoryLine,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.6)),
                              const SizedBox(height: 26),
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: _gold,
                                  foregroundColor: _ink,
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                                ),
                                onPressed: () => game.storyChapterVictory.value = null,
                                icon: const Icon(Icons.arrow_forward_rounded),
                                label: const Text('CONTINUE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            ValueListenableBuilder<bool>(
              valueListenable: game.storyFailed,
              builder: (context, failed, _) {
                if (!failed) return const SizedBox.shrink();
                return Positioned.fill(
                  child: ColoredBox(
                    color: const Color(0xF209090D),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.shield_outlined, color: _gold, size: 54),
                            const SizedBox(height: 18),
                            const Text('THE JOURNEY ENDS',
                              style: TextStyle(color: _gold, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 2)),
                            const SizedBox(height: 12),
                            const Text('Your champion has fallen. The campaign is saved as an ended run. Return to the main menu to begin a fresh challenge.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white70, height: 1.6)),
                            const SizedBox(height: 24),
                            FilledButton(
                              style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _ink),
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('RETURN TO MAIN MENU'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            ValueListenableBuilder<String?>(
              valueListenable: game.storyEnding,
              builder: (context, ending, _) {
                if (ending == null) return const SizedBox.shrink();
                return Positioned.fill(
                  child: ColoredBox(
                    color: const Color(0xF009090D),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.workspace_premium_rounded, color: _gold, size: 58),
                              const SizedBox(height: 18),
                              const Text('THE SHATTERED CROWN',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: _gold, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 2)),
                              const SizedBox(height: 8),
                              const Text('CAMPAIGN COMPLETE',
                                style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 2)),
                              const SizedBox(height: 22),
                              Text(ending,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white, fontSize: 16, height: 1.6)),
                              const SizedBox(height: 28),
                              FilledButton(
                                style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _ink),
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('RETURN TO MAIN MENU'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            CombatHud(game: game),
            Positioned(left: 0, right: 0, bottom: 0, child: TouchControls(game: game)),
          ],
        );
      }),
    );
  }
}
