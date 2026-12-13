class ArenaData {
  final String id, name, culture, description, environment;
  final int palette;
  final bool hasHazards;
  const ArenaData({required this.id, required this.name, required this.culture, required this.description, required this.environment, required this.palette, this.hasHazards = false});
}
const arenas = <ArenaData>[
  ArenaData(id: 'ile-ife-courtyard', name: 'Courtyard of Ile-Ife', culture: 'Yoruba', description: 'A royal courtyard framed by carved pillars, bronze-inspired reliefs and sacred groves.', environment: 'savanna_courtyard', palette: 0xFFB66A36),
  ArenaData(id: 'storm-throne', name: 'The Storm Throne', culture: 'Yoruba-inspired mythic realm', description: 'A high stone platform beneath a thunderstorm, with lightning illuminating the horizon.', environment: 'storm_cliffs', palette: 0xFF536A9C, hasHazards: true),
  ArenaData(id: 'kingdom-of-kush', name: 'Kingdom of Kush', culture: 'Kushite / Nubian', description: 'Sandstone pylons, desert cliffs and a ceremonial arena beneath the sun.', environment: 'desert_temple', palette: 0xFFC99A55),
  ArenaData(id: 'baobab-ancestral-ground', name: 'Ancestral Baobab', culture: 'West African-inspired fantasy', description: 'An ancient baobab grove with fireflies, carved stones and drifting embers.', environment: 'baobab_grove', palette: 0xFF4F7650, hasHazards: true),
  ArenaData(id: 'great-rift', name: 'The Great Rift', culture: 'East African-inspired fantasy', description: 'A volcanic plateau overlooking a vast rift valley and distant acacia plains.', environment: 'rift_valley', palette: 0xFFB85B3C),
];