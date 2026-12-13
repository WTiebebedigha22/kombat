# Blender rigging pipeline

## What this creates

`tool/blender/rig_static_characters.py` imports the six current static GLBs, builds a basic humanoid armature, assigns proximity-based vertex weights, authors eight starter animation clips (idle, walk, punch, kick, block, hit, jump and knockdown), and exports a GLB draft.

This is an **automatic blocking pass**, not production rigging. It cannot infer wings, tails, loose robes, weapons, shields or culturally specific costume construction reliably. Horus and Anubis need non-human head/appendage review; props should generally be separate rigid objects. Generated files go to `assets/models/rigged-drafts/` and never overwrite source assets.

## Requirements

- Blender 4.2 or newer with the glTF 2.0 importer/exporter enabled.
- A working copy of the repository and the original files in `assets/models/generic/`.

## Run

From the repository root:

```bash
blender --background --python tool/blender/rig_static_characters.py -- \
  --input-dir assets/models/generic \
  --output-dir assets/models/rigged-drafts
```

To regenerate drafts:

```bash
blender --background --python tool/blender/rig_static_characters.py -- \
  --input-dir assets/models/generic \
  --output-dir assets/models/rigged-drafts --overwrite
```

To process one model, add `--models horus_egyptian_god.glb`. The weight falloff can be tuned with `--weight-falloff 0.075`; larger values produce broader blending.

## Required review before runtime integration

1. Open each exported draft in Blender and inspect its armature and NLA actions.
2. Scrub every clip and check shoulder, elbow, hip and knee deformation.
3. Fix accessory weighting, facial features, clothing, wings, tails and other non-standard anatomy.
4. Confirm the GLB exports with named animation clips and that Flame 3D can play each clip.
5. Move only approved files into the production asset directory and update the asset register.

The initial profile notes are in `tool/blender/rig_profiles.json`. This is deliberately conservative: automatic proportions are only a starting point, and the profile notes call out the model-specific review risks.
