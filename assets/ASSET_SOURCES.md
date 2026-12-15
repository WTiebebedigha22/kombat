# KomBat CC0 3D asset register

Every binary below is a Mint-original GLB published under CC0 1.0 Universal. The published licence permits personal and commercial use, modification and redistribution without attribution. The importer verifies the GLB signature and exact published byte size before writing each file.

## Fighter prototypes

| Repository file | Model | Intended use | Published size | Source |
|---|---|---|---:|---|
| `assets/models/generic/horus_egyptian_god.glb` | Horus Egyptian God | Player 1 visual prototype | 2,291,088 bytes | [Mint](https://mint.gg/free-3d-models/horus-egyptian-god) |
| `assets/models/generic/anubis_warrior.glb` | Anubis Warrior Character | Player 2 visual prototype | 2,112,872 bytes | [Mint](https://mint.gg/free-3d-models/anubis-warrior-character) |
| `assets/models/generic/maasai_warrior.glb` | Maasai Warrior Character | East African-inspired fighter reference | 1,791,964 bytes | [Mint](https://mint.gg/free-3d-models/maasai-warrior-character) |
| `assets/models/generic/zulu_warrior.glb` | Zulu Warrior Character | Southern African-inspired fighter reference | 1,711,428 bytes | [Mint](https://mint.gg/free-3d-models/zulu-warrior-character) |
| `assets/models/generic/african_king.glb` | African King in Royal Robes | West African-inspired fighter / NPC reference | 2,505,560 bytes | [Mint](https://mint.gg/free-3d-models/african-king-in-royal-robes) |
| `assets/models/generic/egyptian_pharaoh.glb` | Ancient Egyptian Pharaoh | Historical NPC / alternate reference | 1,844,464 bytes | [Mint](https://mint.gg/free-3d-models/ancient-egyptian-pharaoh) |

| `assets/models/generic/african_queen.glb` | African Queen in Royal Dress | Generic West African royal figure reference; not a definitive depiction of a named Orisha | 2,504,648 bytes | [Mint](https://mint.gg/free-3d-models/african-queen-in-royal-dress) |
| `assets/models/generic/african_woman.glb` | African Woman in Traditional Dress | Generic West African female figure reference | 2,965,360 bytes | [Mint](https://mint.gg/free-3d-models/african-woman-in-traditional-dress) |
| `assets/models/generic/african_man.glb` | African Man in Traditional Dress | Generic West African male figure reference | 1,477,484 bytes | [Mint](https://mint.gg/free-3d-models/african-man-in-traditional-dress) |
| `assets/models/generic/ancient_egyptian_queen.glb` | Ancient Egyptian Queen | Egyptian historical character reference only | 1,995,700 bytes | [Mint](https://mint.gg/free-3d-models/ancient-egyptian-queen) |

## Arena and environment models

| Repository file | Model | Intended use | Published size | Source |
|---|---|---|---:|---|
| `assets/models/arena/egyptian_temple.glb` | Ancient Egyptian Temple | Kingdom of Kush / desert temple backdrop | 3,056,384 bytes | [Mint](https://mint.gg/free-3d-models/ancient-egyptian-temple) |
| `assets/models/arena/african_round_hut.glb` | African Round Hut | Ile-Ife courtyard / ancestral village set dressing | 2,367,452 bytes | [Mint](https://mint.gg/free-3d-models/african-round-hut) |
| `assets/models/arena/low_poly_baobab.glb` | Low Poly Baobab Tree | Ancestral grove landmark | 1,207,172 bytes | [Mint](https://mint.gg/free-3d-models/low-poly-baobab-tree) |
| `assets/models/arena/low_poly_acacia.glb` | Low-Poly Savanna Acacia Tree | Great Rift / savanna environment | 12,180 bytes | [Mint](https://mint.gg/free-3d-models/low-poly-savanna-acacia-tree) |

## Technical caveat

The imported character figures are static meshes without skeletons, skin weights or animation clips. Four additional CC0 references are available for the expanded roster. The African Queen, African Woman and African Man assets are generic costume/figure references, not verified portrayals of Ọ̀ṣun, Ọya or Anansi. Mami Wata and Nana Buluku still need dedicated, culturally reviewed character models; do not substitute unrelated cultural figures. Horus and Anubis are currently loaded as the two in-game visual prototypes, but their attack, idle, hit and knockout animations still need rigging and retargeting. The Maasai, Zulu and African King models remain source references until they receive the same treatment.

Keep original binaries intact. Put Blender-rigged derivatives under `assets/models/rigged/` and retain a record of the source model and derivative export settings.

## Reproducible import

Run `python3 tool/download_assets.py` from the repository root. The `.github/workflows/import-cc0-assets.yml` workflow also downloads, validates and commits the binary files to the asset-import feature branch. All source URLs and file sizes are defined in the script.
