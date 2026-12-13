# KomBat — Legends of the Ancestors

An original African-mythology-inspired 1v1 fighting game built with Flutter and Flame 3D.

KomBat takes inspiration from the competitive fighting-game genre: readable rounds, distinct fighters, specials, a CPU rival, arcade progression and dramatic arenas. It does not reuse Mortal Kombat characters, names, music, animations, UI or proprietary assets.

## Current foundation

- Flutter + Flame 3D.
- 1v1 fighter components, health, hitboxes, punch, kick, blocking and knockback.
- CPU opponent with novice, adept and champion reaction profiles.
- Match lifecycle with round scoring and timed round transitions.
- Mode-selection screen: Arcade, Versus CPU, Local Versus, Practice, Survival and Time Attack.
- Six selectable visual fighter prototypes: Horus, Anubis, Maasai Warrior, Zulu Warrior, The Royal Champion and The Pharaoh.
- Five selectable arenas with procedural 3D architecture and imported African / Egyptian landmarks.
- Ten imported CC0 GLB assets, with source and licence register.

## Controls

Player 1: W/A/D to jump / move back / move forward; J punch; K kick; L block.
Player 2 (Local Versus): Arrow keys to move; Numpad 1 punch; Numpad 2 kick; Numpad 3 block.

## Modes

The mode selector and initial rules are wired. Some mode-specific systems remain in development: full arcade ladder and boss progression, endless survival waves, the 99-second time-attack clock, practice reset/infinite-health tools, touch controls and gamepad support. These are not yet represented as finished features.

## Assets

See assets/ASSET_SOURCES.md. Ten CC0 GLB binaries are committed under `assets/models/`. The game currently loads Horus and Anubis as the default player visuals and uses the other models for roster selection and arena dressing. The source character models are static, unrigged meshes; they need skeletons, skin weights and retargeted combat animations before they can move like production fighting-game characters.

The reproducible importer is `python3 tool/download_assets.py`. GitHub Actions also downloads and validates the registered files. To preview or edit models, open them in Blender or another glTF viewer.

## Development

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Planned production milestones

1. Rig and retarget the imported fighter models; add original combat animation sets.
2. Expand arena dressing, lighting, camera choreography and interactive hazards.
3. Replace fixed-duration attacks with startup, active and recovery frames.
4. Add combo routes, special moves, meter, throws, launchers, knockdowns and original finishers.
5. Complete all six mode-specific session loops.
6. Add touch/gamepad input, audio, accessibility and Android performance profiling.

## Character roster

The initial selectable visual prototypes are listed in `lib/models/character_data.dart`. They combine Egyptian deities with African cultural warrior references. They are not all deities, and the game must not mislabel historical or cultural archetypes as gods. Next roster expansion should prioritize well-sourced figures from Yoruba, Akan, Fon, Igbo, Kushite, and other distinct traditions.

## Cultural approach

The roster will represent distinct traditions rather than treating Africa as one mythology. Character bios and abilities should be reviewed against credible cultural sources, and mythological figures should be treated respectfully. Game mechanics and visual interpretations will be original.
