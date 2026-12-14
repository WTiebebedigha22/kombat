import '../components/fighters/fighter_state.dart';
import 'move.dart';

class CharacterData {
  final String id;
  final String name;
  final String culture;
  final String description;
  final double health;
  final double speed;
  final double punchDamage;
  final double kickDamage;
  final double specialDamage;
  final double specialRange;
  final String specialMoveName;
  final String specialMoveDescription;
  final List<Move> specialMoves;
  final String modelPath;
  final String portraitPath;
  final double punchStartupMultiplier;
  final double kickStartupMultiplier;
  final double parryWindow;
  final double counterDamage;

  const CharacterData({
    required this.id,
    required this.name,
    required this.culture,
    required this.description,
    this.health = 100,
    this.speed = 2.5,
    this.punchDamage = 10,
    this.kickDamage = 15,
    this.specialDamage = 26,
    this.specialRange = 2.4,
    this.specialMoveName = 'Ancestor Strike',
    this.specialMoveDescription = 'A focused burst of ancestral energy.',
    this.specialMoves = const [],
    required this.modelPath,
    this.portraitPath = '',
    this.punchStartupMultiplier = 1.0,
    this.kickStartupMultiplier = 1.0,
    this.parryWindow = 0.16,
    this.counterDamage = 8,
  });
}

/// Initial roster uses imported CC0 visual prototypes.
/// All imported models are static until rigged and animation-retargeted.
const characterRoster = <CharacterData>[
  CharacterData(
    id: 'horus',
    specialMoves: [Move(name: 'Eye of the Sky', state: FighterState.special, damage: 28, startupFrames: 11, activeFrames: 7, recoveryFrames: 24, range: 3.5, isSpecial: true, hitboxHeight: 0.8, verticalOffset: 1.0, meterCost: 45)],
    name: 'Horus',
    culture: 'Ancient Egyptian',
    description: 'Falcon-headed deity prototype; precision and aerial combat archetype.',
    health: 100,
    speed: 2.7,
    punchDamage: 10,
    kickDamage: 15,
    specialDamage: 28,
    specialRange: 2.9,
    punchStartupMultiplier: 0.9,
    kickStartupMultiplier: 1.05,
    parryWindow: 0.18,
    counterDamage: 9,
    specialMoveName: 'Eye of the Sky',
    specialMoveDescription: 'A fast, long-reaching burst of focused solar force.',
    modelPath: 'assets/models/generic/horus_egyptian_god.glb',
  ),
  CharacterData(
    id: 'anubis',
    specialMoves: [Move(name: 'Scales of Judgment', state: FighterState.special, damage: 34, startupFrames: 21, activeFrames: 5, recoveryFrames: 34, range: 2.0, isSpecial: true, hitboxHeight: 1.2, verticalOffset: 0.8, launches: true, meterCost: 50)],
    name: 'Anubis',
    culture: 'Ancient Egyptian',
    description: 'Jackal-headed warrior prototype; measured, punishing combat archetype.',
    health: 110,
    speed: 2.3,
    punchDamage: 11,
    kickDamage: 16,
    specialDamage: 32,
    specialRange: 2.2,
    punchStartupMultiplier: 1.12,
    kickStartupMultiplier: 1.12,
    parryWindow: 0.14,
    counterDamage: 11,
    specialMoveName: 'Scales of Judgment',
    specialMoveDescription: 'A heavy close-range judgment strike.',
    modelPath: 'assets/models/generic/anubis_warrior.glb',
  ),
  CharacterData(
    id: 'maasai-warrior',
    specialMoves: [Move(name: 'Rift Spear', state: FighterState.special, damage: 24, startupFrames: 8, activeFrames: 5, recoveryFrames: 26, range: 4.0, isSpecial: true, hitboxHeight: 0.55, verticalOffset: 0.95, meterCost: 40)],
    name: 'Maasai Warrior',
    culture: 'Maasai',
    description: 'Spear-bearing warrior reference; agile reach-focused combat archetype.',
    health: 95,
    speed: 2.8,
    punchDamage: 9,
    kickDamage: 14,
    specialDamage: 24,
    specialRange: 3.4,
    punchStartupMultiplier: 0.92,
    kickStartupMultiplier: 0.95,
    parryWindow: 0.15,
    counterDamage: 8,
    specialMoveName: 'Rift Spear',
    specialMoveDescription: 'A quick extended-range spear technique.',
    modelPath: 'assets/models/generic/maasai_warrior.glb',
  ),
  CharacterData(
    id: 'zulu-warrior',
    specialMoves: [Move(name: 'Shieldbreaker', state: FighterState.special, damage: 29, startupFrames: 14, activeFrames: 8, recoveryFrames: 29, range: 2.8, isSpecial: true, hitboxHeight: 1.25, verticalOffset: 0.9, launches: true, meterCost: 55)],
    name: 'Zulu Warrior',
    culture: 'Zulu',
    description: 'Shield-and-spear warrior reference; defensive counter-fighting archetype.',
    health: 115,
    speed: 2.2,
    punchDamage: 11,
    kickDamage: 14,
    specialDamage: 27,
    specialRange: 2.5,
    punchStartupMultiplier: 1.08,
    kickStartupMultiplier: 1.08,
    parryWindow: 0.22,
    counterDamage: 12,
    specialMoveName: 'Shieldbreaker',
    specialMoveDescription: 'A powerful, measured counter strike.',
    modelPath: 'assets/models/generic/zulu_warrior.glb',
  ),
  CharacterData(
    id: 'african-king',
    specialMoves: [Move(name: 'Royal Decree', state: FighterState.special, damage: 27, startupFrames: 12, activeFrames: 9, recoveryFrames: 28, range: 3.1, isSpecial: true, hitboxHeight: 0.95, verticalOffset: 0.8, meterCost: 48)],
    name: 'The Royal Champion',
    culture: 'West African-inspired',
    description: 'Royal staff-bearing fighter reference; balanced combat archetype.',
    health: 105,
    speed: 2.4,
    punchDamage: 10,
    kickDamage: 15,
    specialDamage: 26,
    specialRange: 2.8,
    punchStartupMultiplier: 1.0,
    kickStartupMultiplier: 1.0,
    parryWindow: 0.17,
    counterDamage: 10,
    specialMoveName: 'Royal Decree',
    specialMoveDescription: 'A balanced sweeping staff technique.',
    modelPath: 'assets/models/generic/african_king.glb',
  ),
  CharacterData(
    id: 'pharaoh',
    specialMoves: [Move(name: 'Sunfire Rupture', state: FighterState.special, damage: 32, startupFrames: 18, activeFrames: 10, recoveryFrames: 36, range: 3.2, isSpecial: true, hitboxHeight: 1.5, verticalOffset: 0.7, launches: true, meterCost: 60)],
    name: 'The Pharaoh',
    culture: 'Ancient Egyptian',
    description: 'Royal combatant reference; heavy, deliberate combat archetype.',
    health: 110,
    speed: 2.2,
    punchDamage: 11,
    kickDamage: 16,
    specialDamage: 30,
    specialRange: 2.5,
    punchStartupMultiplier: 1.1,
    kickStartupMultiplier: 1.08,
    parryWindow: 0.15,
    counterDamage: 11,
    specialMoveName: 'Sunfire Rupture',
    specialMoveDescription: 'A heavy blast of royal solar energy.',
    modelPath: 'assets/models/generic/egyptian_pharaoh.glb',
  ),
];
