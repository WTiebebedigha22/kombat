# KomBat — Legends of the Ancestors

**An original 3D fighting game inspired by African mythology, built with Flutter, Dart and Flame 3D.**

KomBat brings a growing roster of legendary champions into fast, readable one-on-one combat. Choose a fighter, master their moves, challenge a CPU rival, progress through a campaign or compete in a knockout tournament.

KomBat is an original project. It does not use Mortal Kombat characters, storylines, names, music, animations, interface assets or other proprietary game content.

## At a glance

- **16 playable fighters** drawing on Ancient Egyptian, Yoruba, Maasai, Zulu, Akan/Asante, Fon/Dahomey and West/Central African water-spirit traditions.
- **Five arenas** combining procedural 3D environments with African and Egyptian architectural references.
- **Multiple ways to fight:** Story, Arcade, Tournament, Boss Challenge, Versus CPU, Local Versus, Practice, Survival and Time Attack.
- **A responsive combat system** with timed attacks, blocks, throws, launchers, parries, specials, finishers, hit confirms and combo chains.
- **Adaptive CPU opponents** with selectable difficulty and match-local attack-pattern recognition.
- **Local progression saves** for supported campaign, tournament and challenge modes.

## Game modes

| Mode | What to expect |
| --- | --- |
| **Story** | Play *The Shattered Crown*, an original eight-chapter campaign with chapter briefings, rival dialogue, saved progress and champion-specific endings. |
| **Arcade** | Fight through a sequence of CPU opponents and pursue a high-score run. |
| **Tournament** | Enter an eight- or sixteen-fighter knockout bracket. Results and the next match are saved locally so a run can be resumed. |
| **Boss Challenge** | Take on a five-guardian gauntlet featuring Anubis, Ṣàngó, Amanirenas, Mansa Musa and Nana Buluku. Each encounter raises the challenge. |
| **Versus CPU** | Choose a fighter and test your skills against a computer-controlled opponent. |
| **Local Versus** | Play head-to-head using the two-player keyboard layout. |
| **Practice** | Work on movement, timing and attack sequences without the pressure of a standard progression run. |
| **Survival** | See how long you can last against successive opposition. |
| **Time Attack** | Take on the challenge against the clock. |

Mode availability and individual mechanics continue to evolve as development progresses.

## Combat

KomBat uses explicit startup, active and recovery timing for attacks. Hitboxes are active only during the appropriate attack frames and follow the fighter during movement.

The combat systems include:

- Punches, kicks, blocking, jumping and knockback.
- Character specials, launchers, throws, parries and finishers.
- Hit-confirm windows for eligible follow-up attacks.
- Combo tracking, escalating combo damage and a capped damage bonus.
- Round scoring and timed transitions between rounds.
- CPU reaction profiles for Novice, Adept and Champion difficulty.
- Adaptive CPU defence that responds to patterns observed during a match.
- Arena-specific presentation and hazard systems.

Attack inputs are edge-triggered: release an attack key before pressing it again. Movement and block inputs are held while the key remains down.

## Keyboard controls

### Player 1

| Action | Key |
| --- | --- |
| Move | W / A / S / D |
| Punch | J |
| Kick | K |
| Block | L |
| Special | H |
| Launcher | Y |
| Throw | U |
| Parry | I |
| Finisher | O |

### Player 2

| Action | Key |
| --- | --- |
| Move | Arrow keys |
| Punch | Numpad 1 |
| Kick | Numpad 2 |
| Block | Numpad 3 |
| Special | Numpad 4 |
| Throw | Numpad 5 |
| Launcher | Numpad 6 |
| Parry | Numpad 7 |
| Finisher | Numpad 8 |

The two-player layout is intended for a keyboard with a numeric keypad. Gamepad input is also part of the project; actual device mappings depend on the controller and platform.

## Technology

- **Flutter / Dart** — application and game integration.
- **Flame 3D** — game loop, world and 3D rendering.
- **Shared Preferences** — local campaign, tournament and challenge progress.
- **Audioplayers** — music and sound playback.
- **Gamepads** — controller input integration.
- **Vector Math** — 3D movement and spatial calculations.

## Getting started

### Requirements

- Flutter SDK with Dart **3.12.2 or newer**.
- A supported Flutter development target (Android, desktop or web).
- Android Studio / Android SDK when running on Android.
- Git.

Check the local Flutter installation first:

~~~bash
flutter doctor
~~~

### Set up the project

~~~bash
git clone https://github.com/WTiebebedigha22/kombat.git
cd kombat
flutter pub get
flutter run
~~~

If more than one device is connected, list the available targets and select one:

~~~bash
flutter devices
flutter run -d <device-id>
~~~

### Validate changes

Run static analysis and the automated test suite before submitting changes:

~~~bash
flutter analyze --no-fatal-infos
flutter test
~~~

The GitHub Actions workflows also run Flutter validation and an Android release build. The Android workflow regenerates the platform scaffold before building so the checked-in Flutter source remains the source of truth for generated Android project files.

## Repository layout

~~~text
kombat/
├── android/                 # Android platform project
├── assets/
│   ├── audio/                # Music and sound effects
│   └── models/               # Fighter and arena GLB assets
├── docs/                     # Character lore and gameplay roadmap
├── ios/                      # iOS platform project
├── lib/
│   ├── components/            # Fighters, hitboxes and game components
│   ├── game/                  # Game lifecycle and progression
│   ├── models/                # Fighters, arenas, modes and campaign data
│   ├── screens/               # Menus and game-facing screens
│   └── systems/               # Combat, AI, input, audio and arena systems
├── test/                      # Unit and widget tests
├── tool/                      # Asset generation and validation tools
└── pubspec.yaml               # Dependencies and Flutter asset declarations
~~~

## Assets and creative direction

KomBat combines original generated character assets with imported environment and model assets. The repository includes the tools and source manifests used by the project; review those records before redistributing individual third-party assets. Audio assets are stored under assets/audio/, and GLB models are organised under assets/models/.

The visual direction draws on African and Egyptian history, mythology and design traditions. Character lore is documented in [docs/CHARACTER_LORE_NOTES.md](docs/CHARACTER_LORE_NOTES.md), while planned gameplay work is tracked in [docs/GAMEPLAY_ROADMAP.md](docs/GAMEPLAY_ROADMAP.md).

## Contributing

1. Create a focused feature or fix branch from the latest master.
2. Keep gameplay changes deterministic and cover important rules with tests.
3. Run flutter analyze --no-fatal-infos and flutter test.
4. Describe player-facing changes, validation performed and any asset/licensing implications in the pull request.

## Project status

KomBat is actively being developed. Features, balance, platform support and presentation may change between revisions. The automated checks are the best indicator of the current repository health.

---

**KomBat — Legends of the Ancestors**  
Original characters. Distinct arenas. One fight at a time.
