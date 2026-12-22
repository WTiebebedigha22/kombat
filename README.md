# KomBat — Legends of the Ancestors

**An original 3D fighting game inspired by African mythology, built with Flutter, Dart and Flame 3D.**

Choose a champion, learn their moves and fight across a growing roster of legendary characters and distinctive arenas. KomBat combines arcade-style one-on-one combat with story progression, tournaments, boss encounters and local multiplayer.

KomBat is an original project. It does not use Mortal Kombat characters, storylines, names, music, animations, interface assets or other proprietary game content.

## Highlights

- **16 selectable fighters** inspired by distinct African and Egyptian histories and traditions.
- **Five arenas** with procedural 3D architecture, imported landmarks and selected stage hazards.
- **Nine game modes**, including Story, Arcade, Tournament, Boss Challenge, Versus CPU, Local Versus, Practice, Survival and Time Attack.
- **Character-specific specials** with individual names, damage profiles, reach and frame data.
- **Advanced combat** with hit confirms, combo chains, launchers, throws, parries, finishers and air recovery.
- **Adaptive CPU opponents** with Novice, Adept and Champion difficulty profiles.
- **Local progression saves** for supported story, tournament and boss-challenge runs.
- **Keyboard, touchscreen and gamepad input paths**, depending on platform.

## Game modes

| Mode | Description |
| --- | --- |
| **Story — The Shattered Crown** | An original eight-chapter campaign. Choose a champion, read each chapter briefing, fight a curated sequence of rivals and unlock a champion-specific epilogue. Progress is saved locally and can be resumed. |
| **Arcade** | Take on a sequence of CPU opponents in a classic single-player run. |
| **Tournament** | Enter an eight- or sixteen-fighter single-elimination bracket. Choose your champion, arena and difficulty; tournament progress is saved locally for resuming. |
| **Boss Challenge** | Fight through five guardians: Anubis, Ṣàngó, Amanirenas, Mansa Musa and Nana Buluku. Each encounter increases the challenge and moves the fight to a themed arena. |
| **Versus CPU** | Select a fighter and challenge a computer-controlled opponent. |
| **Local Versus** | Play head-to-head on one device using the two-player keyboard layout or supported controllers. |
| **Practice** | Train against a stationary dummy. Configure dummy defence, health, damage scaling and positioning; review hitboxes and frame data; track damage, clean hits, throws and combo records. |
| **Survival** | Test how long you can last against successive opponents. |
| **Time Attack** | Complete the challenge against the clock. |

Story, tournament and boss-challenge runs store their progression locally on the device. Starting a new run may replace the active run for that mode.

## Combat systems

KomBat uses explicit startup, active and recovery timing for attacks. Hitboxes are enabled during active frames and follow the fighter during movement.

Current combat systems include:

- Punches, kicks, blocking, jumping and knockback.
- Character-specific specials and super meter.
- Launchers, throws, parries, finishers and air recovery.
- Hit-confirm cancel windows for eligible follow-up attacks.
- Combo tracking, combo damage scaling and bounded juggle extensions.
- Round scoring and timed round transitions.
- Character-tuned attack frame data and parry/counter profiles.
- Arena hazard cycles in selected stages.
- CPU reaction profiles and match-local opponent pattern recognition.

### Meter, combos and finishers

Clean hits build super meter; blocked hits grant a smaller amount. Character specials consume meter and use their own attack timing and hitbox profiles.

Consecutive clean hits form a combo inside a short link window. Follow-up damage is scaled to reward confirms without allowing unbounded damage, and airborne juggle extensions are capped. Throws that connect at the same time at close range can resolve as a throw tech.

A finisher is available when the opponent is at low health, the attacker has enough meter and the fighters are within range. Finishers are model-independent cinematic sequences, are limited per round and are disabled in Practice.

### Parry and air recovery

Parry is a timing action rather than a held guard. A successful parry interrupts the incoming attack, applies the defender's counter damage and grants meter. CPU parry decisions are influenced by difficulty.

A launched fighter can attempt one air recovery during the early launch window. A successful recovery returns the fighter to the arena floor, resets the active combo/juggle tracking for that launch and provides a short recovery window.

### Adaptive CPU

CPU fighters observe attack-state transitions during a match and track repeated punches, kicks and specials. Repeated quick attacks encourage stronger guard responses; repeated heavy attacks or specials can increase the chance of a timed parry. The adaptation is match-local and bounded by the selected difficulty—it is not persistent player profiling or machine-learning training.

### Arena hazards

The Storm Throne and Ancestral Baobab include deterministic floor-hazard cycles: a warning phase, a short active danger lane and a cooldown. The danger alternates between left and right lanes. Fighters in the active lane can be hit; airborne fighters avoid floor hazards. Other arenas remain hazard-free.

## Controls

### Keyboard — Player 1

| Action | Key |
| --- | --- |
| Jump | W |
| Move left / right | A / D |
| Air recovery | S |
| Punch | J |
| Kick | K |
| Block | L |
| Special | H |
| Launcher | Y |
| Throw | U |
| Parry | I |
| Finisher | O |

### Keyboard — Player 2

| Action | Key |
| --- | --- |
| Jump | Arrow Up |
| Move left / right | Arrow Left / Arrow Right |
| Air recovery | Arrow Down |
| Punch | Numpad 1 |
| Kick | Numpad 2 |
| Block | Numpad 3 |
| Special | Numpad 4 |
| Throw | Numpad 5 |
| Launcher | Numpad 6 |
| Parry | Numpad 7 |
| Finisher | Numpad 8 |

The Player 2 layout requires a keyboard with a numeric keypad. Attack inputs are edge-triggered: release an attack key before pressing it again. Movement and block are held inputs.

### Touch controls

On supported phone and tablet layouts, on-screen controls provide movement, attacks, parry, finisher and air recovery actions for Player 1.

### Gamepads

KomBat detects supported Bluetooth and USB HID controllers where the operating system exposes them to the app. The first connected controller controls Player 1; in Local Versus, a second controller can control Player 2.

| Gamepad input | Action |
| --- | --- |
| Left stick / D-pad | Move, jump and air recovery |
| A / Cross | Punch |
| B / Circle | Kick |
| X / Square (hold) | Block |
| Y / Triangle | Character special |
| Left bumper / L1 | Launcher |
| Right bumper / R1 | Throw |
| Left trigger / L2 | Parry |
| Right trigger / R2 | Finisher |

Controller labels use the standard Xbox layout; PlayStation equivalents are shown alongside them. Device mappings can vary by controller and platform.

## Fighter roster

The selectable roster is defined in the game data and currently includes:

- Horus
- Anubis
- Maasai Warrior
- Zulu Warrior
- The Royal Champion
- The Pharaoh
- Ṣàngó
- Ọ̀ṣun
- Ọya
- Anansi
- Mami Wata
- Nana Buluku
- Yemoja
- Queen Amina
- Amanirenas
- Mansa Musa

The roster represents different traditions and character archetypes rather than treating Africa as a single mythology. Mami Wata represents diverse regional water-spirit traditions; Anansi is a storytelling trickster; warrior archetypes are not presented as deities. See [docs/CHARACTER_LORE_NOTES.md](docs/CHARACTER_LORE_NOTES.md) for the cultural framing.

## Technology

- **Flutter and Dart** — application and game integration.
- **Flame 3D** — game loop, world and 3D rendering.
- **Shared Preferences** — local mode progression.
- **Audioplayers** — music and sound playback.
- **Gamepads** — controller input integration.
- **Vector Math** — 3D movement and spatial calculations.

## Getting started

### Requirements

- Flutter SDK with Dart **3.12.2 or newer**.
- Git.
- Android Studio and Android SDK when developing for Android.
- A supported Flutter target for the platform you intend to run.

Check the local Flutter installation:

~~~bash
flutter doctor
~~~

### Set up

~~~bash
git clone https://github.com/WTiebebedigha22/kombat.git
cd kombat
flutter pub get
flutter run
~~~

If more than one device is connected, list available targets and select one:

~~~bash
flutter devices
flutter run -d <device-id>
~~~

### Validate changes

Run analysis and the automated test suite before submitting changes:

~~~bash
flutter analyze --no-fatal-infos
flutter test
~~~

GitHub Actions also runs Flutter validation and an Android release build. The Android workflow regenerates the platform scaffold before building so generated Android project files do not need to be maintained by hand.

## Assets and 3D pipeline

- Imported CC0 model sources are recorded in [assets/ASSET_SOURCES.md](assets/ASSET_SOURCES.md).
- Original fighter models are stored under assets/models/original/.
- Arena and generic character models are stored under assets/models/arena/ and assets/models/generic/.
- Music and sound effects are stored under assets/audio/.
- The original roster and audio generation tools are under tool/.

Several imported and original character models are static, unrigged meshes. A Blender draft-rigging tool is available for experimentation, but its generated skeletons, weights and animation clips are not production-ready. Inspect deformations, accessories and model-specific anatomy before treating a rigged draft as a final character asset. See tool/blender/README.md for the rigging workflow.

Review the source and licence records before redistributing third-party assets. The visual direction draws on African and Egyptian history, mythology and design traditions; character interpretations and gameplay abilities are original creative work.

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

## Contributing

1. Create a focused feature or fix branch from the latest master.
2. Keep gameplay rules deterministic and cover important behavior with tests.
3. Run flutter analyze --no-fatal-infos and flutter test.
4. Describe player-facing changes, validation performed and asset/licensing implications in the pull request.

## Project status

KomBat is actively being developed. Balance, animation quality, platform support and presentation may change between revisions. The [gameplay roadmap](docs/GAMEPLAY_ROADMAP.md) tracks planned work; automated checks are the best indicator of current repository health.

---

**KomBat — Legends of the Ancestors**  
Original characters. Distinct arenas. One fight at a time.
