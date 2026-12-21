# KomBat — Legends of the Ancestors

An original African-mythology-inspired 1v1 fighting game built with Flutter and Flame 3D.

KomBat takes inspiration from the competitive fighting-game genre: readable rounds, distinct fighters, specials, a CPU rival, arcade progression and dramatic arenas. It does not reuse Mortal Kombat characters, names, music, animations, UI or proprietary assets.

## Current foundation

- Flutter + Flame 3D.
- 1v1 fighter components with frame-timed startup / active / recovery windows, hitboxes, punch, kick, blocking, jump and knockback.
- CPU opponent with novice, adept and champion reaction profiles plus match-local pattern recognition that adjusts defensive responses to repeated attacks.
- Match lifecycle with round scoring and timed round transitions.
- Mode-selection screen: Story, Arcade, Versus CPU, Local Versus, Practice, Survival and Time Attack.
- Sixteen selectable fighters spanning Ancient Egyptian, Yoruba, Maasai, Zulu, Akan/Asante, Fon/Dahomey and West/Central African water-spirit traditions.
- Five selectable arenas with procedural 3D architecture and imported African / Egyptian landmarks.
- Ten imported CC0 GLB assets, with source and licence register.

## Combat timing

Punches, kicks, specials and launchers use explicit startup, active and recovery windows on the game update clock. Attack hitboxes are only created during active frames and track the fighter's position. A live combo tracker counts unblocked consecutive hits inside a 1.15-second link window, totals combo damage, retains the best chain and displays the active window in the HUD. A confirmed clean hit opens a short hit-confirm cancel window for a follow-up punch, kick or special; blocked chip damage does not grant a cancel. Holding an attack key does not automatically repeat the move; release and press again.

## Adaptive CPU behaviour

CPU fighters observe attack-state transitions across a match and track repeated punches, kicks and specials. Repeated quick attacks encourage a stronger guard response; repeated heavy attacks or specials increase the chance of a timed parry. The model counts attack transitions rather than render frames, resets between matches and remains bounded by the selected difficulty's reaction profile. This is a lightweight tactical adaptation layer, not persistent player profiling or machine-learning training.

## Controls

Player 1: W/A/D to jump / move back / move forward; J punch; K kick; L block; H special; Y launcher; U throw; I parry; O finisher.
Player 2 (Local Versus): Arrow keys to move; Numpad 1 punch; Numpad 2 kick; Numpad 3 block; Numpad 4 special; Numpad 6 launcher; Numpad 5 throw; Numpad 7 parry; Numpad 8 finisher. Phones and tablets also show on-screen movement and attack controls for Player 1.

Confirmed hits build super meter (12 points per clean hit, 5 against a block). A special costs 50 meter. Each roster fighter has a distinct special name, damage profile, reach and frame-data profile; specials use their own startup, active and recovery windows and are available to both human and CPU fighters.

## Modes

Story, Arcade, Survival and Time Attack progression are implemented in the mode session controller. Practice runs as an endless training session against a stationary dummy. The training HUD tracks damage, clean hits, throws and combo records, and exposes configurable dummy defence (passive, always guard or timed guard), infinite dummy health, a 25–200% damage multiplier, repeatable fighter positioning and independent session-stat reset. Infinite health preserves damage accounting and hit-confirm behavior, so combo practice still works without ending the session. Training tools also toggle a side-view hurtbox/active-hitbox schematic and live startup/active/recovery frame data. The dummy does not attack. Combat now applies diminishing combo damage (10% per follow-up, with a 45% floor), caps airborne juggle extensions at three clean hits, and resolves simultaneous close-range throw inputs as a throw tech. Each current roster fighter has authored model-independent combo route suggestions shown in Practice.

## Assets

See assets/ASSET_SOURCES.md. Ten CC0 GLB binaries are committed under `assets/models/`. The game currently loads Horus and Anubis as the default player visuals and uses the other models for roster selection and arena dressing. The source character models are static, unrigged meshes; they need skeletons, skin weights and retargeted combat animations before they can move like production fighting-game characters.

The reproducible importer is `python3 tool/download_assets.py`. Run `python3 tool/validate_character_rigs.py` to inspect each roster GLB for skeletons and animation clips; use `--require-rigged` as a release gate once rigged models are ready. GitHub Actions also downloads and validates the registered files and reports rig readiness. To preview or edit models, open them in Blender or another glTF viewer.

## Blender rigging pipeline

A Blender-based automatic rigging draft tool is available at `tool/blender/rig_static_characters.py`. It builds a starter humanoid skeleton, proximity-based skin weights and eight draft animation clips for the six static prototype models. Run it with Blender 4.2+ using the instructions in `tool/blender/README.md`. Outputs are intentionally ignored by Git under `assets/models/rigged-drafts/` until reviewed. These are blocking-pass rigs, not production-ready character art: inspect deformations, costume/accessory weighting and model-specific anatomy in Blender before promoting any export into the game.

## Android test builds

The **Build Android test APK** GitHub Actions workflow runs on demand and for qualifying pull requests. It resolves Flutter dependencies, runs static analysis and the test suite, builds a release APK, verifies the output and uploads the installable APK with a SHA-256 checksum as a 30-day workflow artifact. A successful workflow is required before describing an APK as verified.

## Development

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Planned production milestones

1. Rig and retarget the imported fighter models; add original combat animation sets. The runtime already selects matching GLB clips by fighter state when available, while static meshes use the documented fallback.
2. Expand arena dressing, lighting, camera choreography and interactive hazards.
3. Tune startup, active and recovery frames per character and move; add combo routes and cancel windows.
4. Expand the authored combo routes, add original finishers and tune per-character juggle behavior.
5. Complete all six mode-specific session loops.
6. Add touch/gamepad input, audio, accessibility and Android performance profiling.

## Story mode

Story mode introduces **The Shattered Crown**, an original eight-chapter campaign. Choose any playable champion, read the chapter briefing and fight through a curated sequence of rivals. Wins advance the campaign; a loss ends the run. The story is a fictional tournament narrative inspired by distinct African histories and storytelling traditions, not a retelling of sacred narratives or a claim about historical events. Chapter briefings, settings, opponent identities and victory lines are authored in `lib/models/story_campaign.dart`.


## Boss Challenge

Boss Challenge is a five-guardian solo gauntlet featuring Anubis, Ṣàngó, Amanirenas, Mansa Musa and Nana Buluku. Each guardian has a rising health and damage profile, a named encounter banner, a themed arena transition and an increasingly difficult CPU opponent. The gauntlet moves through the Kingdom of Kush, Storm Throne, Great Rift, Ancestral Baobab and Ile-Ife Courtyard. Wins advance to the next guardian; a loss ends the run. Progress is saved locally and can be resumed from the mode menu. Every encounter arena ID is validated against the registered arena catalogue. The encounter roster and stat scaling are defined in `lib/models/boss_challenge.dart`; these are gameplay profiles built on existing fighter models, not claims of canonical lore or new bespoke boss animations.

## Tournament mode

Tournament mode supports eight- and sixteen-fighter single-elimination brackets using the full selectable roster. Choose a champion, arena, difficulty and bracket size; the champion is seeded first and faces a deterministic opponent path through the quarter-final / round-of-16, semi-final and grand final stages. A loss eliminates the run. Active tournaments are saved locally and can be resumed from the mode menu; completed and eliminated runs are retained as terminal outcomes and are not offered as resumable sessions. The tournament bracket is a solo-versus-CPU progression path; other bracket matches are represented by the deterministic seeded path rather than simulated live CPU-versus-CPU bouts.

## Story campaign progress

Story mode saves the selected champion, arena, difficulty and next chapter locally on the device. Leave a run and use **Continue** from the mode menu to resume at the next undefeated rival. Winning a chapter unlocks a short cinematic-style chapter card with setting, narration and rival dialogue before the next fight. Losing ends the run; completing the campaign presents a champion-specific epilogue. Starting a new campaign replaces the previous active run.

## Character roster

The selectable roster is listed in `lib/models/character_data.dart`. It includes Horus, Anubis, Maasai Warrior, Zulu Warrior, The Royal Champion, The Pharaoh, Ṣàngó, Ọ̀ṣun, Ọya, Anansi, Mami Wata, Nana Buluku, Yemoja, Queen Amina, Amanirenas and Mansa Musa. These figures are not interchangeable: Mami Wata represents diverse regional water-spirit traditions, Anansi is a storytelling trickster, and warrior archetypes are not labelled as deities. See `docs/CHARACTER_LORE_NOTES.md` for the cultural framing and current asset status.

## Cultural approach

The roster will represent distinct traditions rather than treating Africa as one mythology. Character bios and abilities should be reviewed against credible cultural sources, and mythological figures should be treated respectfully. Game mechanics and visual interpretations will be original.


### Combat Evolution roster coverage

The authored combo guide now covers all sixteen fighters with at least one fighter-specific route, including launch conversions, spacing confirms and parry-based punishes where appropriate. The finisher catalogue also covers every selectable fighter with a distinct name and flourish; the Royal Champion uses the canonical roster ID `african-king`. These are authored move-guide and finisher identity definitions; production-quality bespoke animations and additional interactive combo-challenge tooling remain future work.

### Character combat profiles and defensive play

The current roster has individual punch/kick startup tuning, parry-window duration and counter-punish damage. Parry is a short timing action (Player 1: **I**, Player 2: **Numpad 7**, or the mobile **PARRY** control). A successful parry interrupts the incoming attacker, deals the defender's character-tuned counter damage and grants meter. The CPU can attempt parries based on difficulty and converts confirmed hits into combo enders when its cancel window is open.

### Air recovery / air tech

A launched fighter can spend one recovery per launch by pressing **S** (Player 1) or **Down Arrow** (Player 2) during the early launch window. The air tech snaps the fighter back to the arena floor with a short recovery animation, resets that fighter's active combo and juggle tracking, and prevents an immediate hit during the recovery animation. The mobile **AIR TECH** control provides the same action. Missing the timing window leaves the normal launch and knockdown sequence unchanged.

### Arena hazards

The Storm Throne and Ancestral Baobab now run deterministic stage-hazard cycles: a warning window, a short active danger lane, then a cooldown before the next pulse. The danger alternates between the left and right floor lanes. Fighters on the marked lane take one guard-reducible hit per pulse; airborne fighters avoid floor hazards. Other arenas remain hazard-free. The game exposes a concise hazard status label for the combat HUD to display.

### Character signature specials

Each roster fighter has an authored special-move profile rather than sharing one generic frame-data preset. Profiles define startup, active and recovery frames, hitbox reach and height, meter cost, damage, vertical placement, and whether a clean hit launches. Horus, the Maasai Warrior, Ọya and Anansi favor speed or counter timing; Anubis, Ṣàngó and Nana Buluku trade longer startup for heavier launch-capable hits; Ọ̀ṣun and Mami Wata emphasize controlled reach; the Royal Champion remains a balanced staff fighter. These profiles remain independent of replacement GLB models.


### Character finishers

All sixteen roster fighters have an original, non-graphic finisher identity and authored combo-route suggestions. Routes are keyed to stable fighter IDs and describe character-specific confirms, launch conversions and defensive punishes. A finisher becomes available when the opponent falls to 20% health or lower, the attacker has at least 50 super meter, and the fighters are within close range. Player 1 presses **O** (or the mobile **FINISH** control); Player 2 presses **Numpad 8** in Local Versus. The 1.35-second cinematic is deterministic and model-independent: combat pauses, the HUD displays the character's finisher name, and the knockout is applied at the end. Finishers can be used once per round and are disabled in Practice.


### Bluetooth and USB gamepad controls

Pair an Xbox, PlayStation, Switch Pro or standard HID controller in the device's Bluetooth settings before opening a fight. KomBat detects controllers connected before or during a match and shows their names in the in-match connection indicator. Wired USB HID controllers are supported where the device/OS exposes them.

| Gamepad input | Combat action |
| --- | --- |
| Left stick / D-pad | Move and jump / air recovery |
| A / Cross | Punch |
| B / Circle | Kick |
| X / Square (hold) | Block |
| Y / Triangle | Character special |
| Left bumper / L1 | Launcher |
| Right bumper / R1 | Throw |
| Left trigger / L2 | Parry |
| Right trigger / R2 | Finisher |

The first connected controller controls Player 1. In Local Versus, the second controller controls Player 2. In CPU modes, additional controllers are ignored so the AI retains Player 2. Keyboard and touchscreen controls remain available at the same time. Controller labels follow the standard Xbox layout; PlayStation labels are shown in parentheses.
