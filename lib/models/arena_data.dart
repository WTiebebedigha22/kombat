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

  ArenaData(id: 'trainingDojo', name: 'Training Dojo', culture: 'Procedural', description: 'A traditional martial arts training hall.', environment: 'procedural_trainingDojo', palette: 0xFF72513A),
  ArenaData(id: 'urbanRooftop', name: 'Urban Rooftop', culture: 'Procedural', description: 'A high-rise rooftop battleground.', environment: 'procedural_urbanRooftop', palette: 0xFF454B55),
  ArenaData(id: 'neonGrid', name: 'Neon Grid', culture: 'Procedural', description: 'A glowing cybernetic combat platform.', environment: 'procedural_neonGrid', palette: 0xFF15152A),
  ArenaData(id: 'desertCanyon', name: 'Desert Canyon', culture: 'Procedural', description: 'A sunlit sandstone canyon arena.', environment: 'procedural_desertCanyon', palette: 0xFFD69F6A),
  ArenaData(id: 'arcticGlacier', name: 'Arctic Glacier', culture: 'Procedural', description: 'A frozen deck framed by crystalline spires.', environment: 'procedural_arcticGlacier', palette: 0xFFCDE9F6),
  ArenaData(id: 'volcanicCaldera', name: 'Volcanic Caldera', culture: 'Procedural', description: 'An obsidian platform ringed by glowing magma.', environment: 'procedural_volcanicCaldera', palette: 0xFF232022),
  ArenaData(id: 'industrialDock', name: 'Industrial Dock', culture: 'Procedural', description: 'A steel pier surrounded by stacked cargo containers.', environment: 'procedural_industrialDock', palette: 0xFF474E57),
  ArenaData(id: 'bambooForest', name: 'Bamboo Forest', culture: 'Procedural', description: 'A mossy clearing among tall bamboo stalks.', environment: 'procedural_bambooForest', palette: 0xFF3B5A37),
  ArenaData(id: 'cyberAlley', name: 'Cyber Alley', culture: 'Procedural', description: 'A neon-lit alley with wet asphalt and metal walls.', environment: 'procedural_cyberAlley', palette: 0xFF1B1E26),
  ArenaData(id: 'ancientTemple', name: 'Ancient Temple', culture: 'Procedural', description: 'A weathered sandstone temple courtyard.', environment: 'procedural_ancientTemple', palette: 0xFFC2B280),
  ArenaData(id: 'subwayPlatform', name: 'Subway Platform', culture: 'Procedural', description: 'A tiled underground platform with safety markings.', environment: 'procedural_subwayPlatform', palette: 0xFF64748B),
  ArenaData(id: 'skyBridge', name: 'Sky Bridge', culture: 'Procedural', description: 'A suspended steel walkway high above the clouds.', environment: 'procedural_skyBridge', palette: 0xFFCBD5E1),
  ArenaData(id: 'graveyardCourtyard', name: 'Graveyard Courtyard', culture: 'Procedural', description: 'A moonlit stone courtyard with iron fencing.', environment: 'procedural_graveyardCourtyard', palette: 0xFF2B2F2B),
];