# KomBat CC0 3D asset register

All listed Mint originals are released under CC0 1.0 Universal. The published licence permits personal and commercial use, modification and redistribution. The importer validates GLB magic bytes and exact published file sizes before saving each binary.

| Repository file | Model | Intended use | Published size | Source |
|---|---|---|---:|---|
| `assets/models/generic/maasai_warrior.glb` | Maasai Warrior Character | East African-inspired fighter prototype | 1,791,964 bytes | [Mint](https://mint.gg/free-3d-models/maasai-warrior-character) |
| `assets/models/generic/zulu_warrior.glb` | Zulu Warrior Character | Southern African-inspired fighter prototype | 1,711,428 bytes | [Mint](https://mint.gg/free-3d-models/zulu-warrior-character) |
| `assets/models/generic/african_king.glb` | African King in Royal Robes | West African-inspired fighter / NPC prototype | 2,505,560 bytes | [Mint](https://mint.gg/free-3d-models/african-king-in-royal-robes) |
| `assets/models/generic/horus_egyptian_god.glb` | Horus Egyptian God | Playable deity prototype | 2,291,088 bytes | [Mint](https://mint.gg/free-3d-models/horus-egyptian-god) |
| `assets/models/generic/anubis_warrior.glb` | Anubis Warrior Character | Playable deity-inspired prototype | 2,112,872 bytes | [Mint](https://mint.gg/free-3d-models/anubis-warrior-character) |
| `assets/models/generic/egyptian_pharaoh.glb` | Ancient Egyptian Pharaoh | Historical NPC / alternate prototype | 1,844,464 bytes | [Mint](https://mint.gg/free-3d-models/ancient-egyptian-pharaoh) |
| `assets/models/arena/egyptian_temple.glb` | Ancient Egyptian Temple | Arena backdrop | 3,056,384 bytes | [Mint](https://mint.gg/free-3d-models/ancient-egyptian-temple) |

## Technical caveat

All seven source models are static meshes without skeletons, skin weights or animation clips. They can be used for visual prototypes and environmental dressing, but are not animated combat-ready fighters. Keep the original binaries intact; rigged derivatives belong under `assets/models/rigged/`.

## Import

Run `python3 tool/download_assets.py`. The GitHub Actions workflow `.github/workflows/import-cc0-assets.yml` also downloads and commits validated binaries to the asset-import feature branch after changes to the importer or workflow.

| `assets/models/arena/african_round_hut.glb` | African Round Hut | Village arena dressing | 2,367,452 bytes | [Mint](https://mint.gg/free-3d-models/african-round-hut) · CC0 1.0 |
| `assets/models/arena/low_poly_baobab.glb` | Low Poly Baobab Tree | Ancestral grove landmark | 1,207,172 bytes | [Mint](https://mint.gg/free-3d-models/low-poly-baobab-tree) · CC0 1.0 |
| `assets/models/arena/low_poly_acacia.glb` | Low-Poly Savanna Acacia Tree | Rift / savanna environment | 12,180 bytes | [Mint](https://mint.gg/free-3d-models/low-poly-savanna-acacia-tree) · CC0 1.0 |
