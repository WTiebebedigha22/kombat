# KomBat — Legends of the Ancestors

An original African-mythology-inspired 1v1 fighting game built with Flutter and Flame 3D.

KomBat takes inspiration from the competitive fighting-game genre: readable rounds, distinct fighters, specials, a CPU rival, arcade progression and dramatic arenas. It does not reuse Mortal Kombat characters, names, music, animations, UI or proprietary assets.

## Current foundation

- Flutter + Flame 3D.
- 1v1 fighter components, health, hitboxes, punch, kick, blocking and knockback.
- CPU opponent with novice, adept and champion reaction profiles.
- Match lifecycle with round scoring and timed round transitions.
- Mode-selection screen: Arcade, Versus CPU, Local Versus, Practice, Survival and Time Attack.
- Data-driven arena catalogue covering Yoruba-inspired, Kushite/Nubian, West African-inspired and East African-inspired environments.
- Asset source register with licence notes.

## Controls

Player 1: W/A/D to jump / move back / move forward; J punch; K kick; L block.
Player 2 (Local Versus): Arrow keys to move; Numpad 1 punch; Numpad 2 kick; Numpad 3 block.

## Modes

The mode selector and initial rules are wired. Some mode-specific systems remain in development: full arcade ladder and boss progression, endless survival waves, the 99-second time-attack clock, practice reset/infinite-health tools, touch controls and gamepad support. These are not yet represented as finished features.

## Assets

See assets/ASSET_SOURCES.md. Free CC0 African character and environment models have been identified. The current Mint character GLBs are static, unrigged meshes; they cannot be used as animated fighters until rigged and retargeted. External binary assets are not committed yet. Use the download helper:

```bash
python3 tool/download_assets.py
```

Then validate GLBs in Blender or another glTF viewer before integrating them into the Flame 3D renderer.

## Development

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Planned production milestones

1. Import and rig original African-inspired fighter models.
2. Build five distinct 3D arenas and their stage lighting / hazards.
3. Replace fixed-duration attacks with startup, active and recovery frames.
4. Add combo routes, special moves, meter, throws, launchers, knockdowns and original finishers.
5. Complete all six mode-specific session loops.
6. Add touch/gamepad input, audio, accessibility and Android performance profiling.

## Cultural approach

The roster will represent distinct traditions rather than treating Africa as one mythology. Character bios and abilities should be reviewed against credible cultural sources, and mythological figures should be treated respectfully. Game mechanics and visual interpretations will be original.
