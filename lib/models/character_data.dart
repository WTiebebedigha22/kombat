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
  });
}

/// Initial roster uses imported CC0 visual prototypes.
/// All imported models are static until rigged and animation-retargeted.
const characterRoster = <CharacterData>[
  CharacterData(
    id: 'horus',
    name: 'Horus',
    culture: 'Ancient Egyptian',
    description: 'Falcon-headed deity prototype; precision and aerial combat archetype.',
    health: 100,
    speed: 2.7,
    punchDamage: 10,
    kickDamage: 15,
    specialDamage: 28,
    specialRange: 2.9,
    specialMoveName: 'Eye of the Sky',
    specialMoveDescription: 'A fast, long-reaching burst of focused solar force.',
    modelPath: 'assets/models/generic/horus_egyptian_god.glb',
  ),
  CharacterData(
    id: 'anubis',
    name: 'Anubis',
    culture: 'Ancient Egyptian',
    description: 'Jackal-headed warrior prototype; measured, punishing combat archetype.',
    health: 110,
    speed: 2.3,
    punchDamage: 11,
    kickDamage: 16,
    specialDamage: 32,
    specialRange: 2.2,
    specialMoveName: 'Scales of Judgment',
    specialMoveDescription: 'A heavy close-range judgment strike.',
    modelPath: 'assets/models/generic/anubis_warrior.glb',
  ),
  CharacterData(
    id: 'maasai-warrior',
    name: 'Maasai Warrior',
    culture: 'Maasai',
    description: 'Spear-bearing warrior reference; agile reach-focused combat archetype.',
    health: 95,
    speed: 2.8,
    punchDamage: 9,
    kickDamage: 14,
    specialDamage: 24,
    specialRange: 3.4,
    specialMoveName: 'Rift Spear',
    specialMoveDescription: 'A quick extended-range spear technique.',
    modelPath: 'assets/models/generic/maasai_warrior.glb',
  ),
  CharacterData(
    id: 'zulu-warrior',
    name: 'Zulu Warrior',
    culture: 'Zulu',
    description: 'Shield-and-spear warrior reference; defensive counter-fighting archetype.',
    health: 115,
    speed: 2.2,
    punchDamage: 11,
    kickDamage: 14,
    specialDamage: 27,
    specialRange: 2.5,
    specialMoveName: 'Shieldbreaker',
    specialMoveDescription: 'A powerful, measured counter strike.',
    modelPath: 'assets/models/generic/zulu_warrior.glb',
  ),
  CharacterData(
    id: 'african-king',
    name: 'The Royal Champion',
    culture: 'West African-inspired',
    description: 'Royal staff-bearing fighter reference; balanced combat archetype.',
    health: 105,
    speed: 2.4,
    punchDamage: 10,
    kickDamage: 15,
    specialDamage: 26,
    specialRange: 2.8,
    specialMoveName: 'Royal Decree',
    specialMoveDescription: 'A balanced sweeping staff technique.',
    modelPath: 'assets/models/generic/african_king.glb',
  ),
  CharacterData(
    id: 'pharaoh',
    name: 'The Pharaoh',
    culture: 'Ancient Egyptian',
    description: 'Royal combatant reference; heavy, deliberate combat archetype.',
    health: 110,
    speed: 2.2,
    punchDamage: 11,
    kickDamage: 16,
    specialDamage: 30,
    specialRange: 2.5,
    specialMoveName: 'Sunfire Rupture',
    specialMoveDescription: 'A heavy blast of royal solar energy.',
    modelPath: 'assets/models/generic/egyptian_pharaoh.glb',
  ),
];
