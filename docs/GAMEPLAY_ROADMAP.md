# KomBat — gameplay systems plan

## Direction
An original African-mythology-inspired 1v1 fighter. Mortal Kombat is a reference for genre structure (rounds, readable combat, character identity, arcade ladder, cinematic presentation and finishers), not for copied characters, names, animations, UI, audio or assets.

## Play modes
- Arcade: sequential AI opponents, difficulty ramp and final boss.
- Versus CPU: configurable AI difficulty and round rules.
- Local Versus: two players on one device / keyboard or controller.
- Practice: infinite health option, reset positions, hitbox display and combo readout.
- Survival: endless opponents, carry-over health and best-streak record.
- Time Attack: defeat opponents before the round timer expires.

## Combat systems
1. Fixed-step combat simulation and frame-independent movement.
2. Attack definitions with startup, active and recovery windows.
3. Light/heavy attacks, launcher, sweep, jump-in, throw, block and dodge.
4. Hit stun, block stun, pushback, knockdown, juggle limits and combo scaling.
5. Input buffer, command parser and per-character special move lists.
6. Collision volumes that follow the fighter and active animation frames.
7. Super meter, special moves, round transitions and original finishers.
8. Touch controls, keyboard and gamepad abstraction.

## CPU opponent
Utility-based controller evaluates range, opponent attack state, own recovery, health and aggression. Planned extensions: defensive habits, move memory, combo routes, anti-spam adaptation, character matchup profiles and training ghosts.

## Character roster direction
Start with a small, well-authored roster: Ṣàngó, Ọ̀ṣun, Ọya, Anansi, Mami Wata, a Kushite champion, and Egyptian mythic figures such as Horus and Sekhmet. Each needs a documented cultural source note, original interpretation, signature style, specials, intro, victory animation and finisher. Avoid flattening distinct traditions into one generic mythology.

## Arena catalogue
See lib/models/arena_data.dart. First environments: Ile-Ife-inspired royal courtyard, storm cliffs, Kushite sandstone temple, ancestral baobab grove and Great Rift volcanic plateau.

## Delivery gates
- Asset licence verified and recorded.
- GLB validates and loads in the chosen renderer.
- Fighter rig and animation clips retarget correctly.
- Combat logic has deterministic unit tests.
- AI tested at each difficulty and cannot act during round transitions.
- Every mode has a complete start, round-end, retry and exit flow.
- Android performance and memory checked on a mid-range device.
