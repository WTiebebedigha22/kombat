#!/usr/bin/env python3
"""Inspect GLB character assets for valid containers, skins and animation clips.

Run normally to produce a readiness report. Pass --require-rigged in a release
pipeline once every listed character is expected to have a skin and animation.
"""
from __future__ import annotations

import argparse
import json
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MODEL_DIR = ROOT / "assets" / "models" / "generic"
CHARACTER_MODELS = (
    "horus_egyptian_god.glb",
    "anubis_warrior.glb",
    "maasai_warrior.glb",
    "zulu_warrior.glb",
    "african_king.glb",
    "egyptian_pharaoh.glb",
    "african_queen.glb",
    "african_woman.glb",
    "african_man.glb",
    "ancient_egyptian_queen.glb",
)
GLB_MAGIC = 0x46546C67
JSON_CHUNK = 0x4E4F534A
REQUIRED_ANIMATIONS = {"idle", "walk", "punch", "kick", "block", "hit", "jump", "knockdown"}


def inspect_glb(path: Path) -> dict:
    data = path.read_bytes()
    if len(data) < 20:
        raise ValueError("file is too small to be a valid GLB")
    magic, version, declared_length = struct.unpack_from("<III", data, 0)
    if magic != GLB_MAGIC:
        raise ValueError("invalid GLB magic header")
    if version != 2:
        raise ValueError(f"unsupported GLB version {version}")
    if declared_length != len(data):
        raise ValueError(
            f"declared length {declared_length} does not match {len(data)} bytes"
        )

    chunk_length, chunk_type = struct.unpack_from("<II", data, 12)
    if chunk_type != JSON_CHUNK:
        raise ValueError("first GLB chunk is not JSON")
    json_end = 20 + chunk_length
    if json_end > len(data):
        raise ValueError("JSON chunk extends beyond file length")
    document = json.loads(data[20:json_end].decode("utf-8").rstrip(" \t\r\n\0"))
    return {
        "skins": len(document.get("skins", [])),
        "animations": [
            animation.get("name") or f"animation_{index + 1}"
            for index, animation in enumerate(document.get("animations", []))
        ],
        "meshes": len(document.get("meshes", [])),
        "nodes": len(document.get("nodes", [])),
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--model-dir",
        type=Path,
        default=MODEL_DIR,
        help="directory containing the registered fighter GLBs",
    )
    parser.add_argument(
        "--require-rigged",
        action="store_true",
        help="fail if any roster model has no skin or animation clips",
    )
    args = parser.parse_args()

    failures = []
    static_models = []
    for filename in CHARACTER_MODELS:
        path = args.model_dir / filename
        if not path.is_file():
            failures.append(f"{filename}: missing file")
            continue
        try:
            metadata = inspect_glb(path)
        except (OSError, ValueError, json.JSONDecodeError, UnicodeDecodeError) as error:
            failures.append(f"{filename}: {error}")
            continue

        animation_names = {name.lower() for name in metadata["animations"]}
        missing_clips = REQUIRED_ANIMATIONS - animation_names
        rigged = metadata["skins"] > 0 and not missing_clips
        if not rigged:
            missing = ", ".join(sorted(missing_clips)) or "skin"
            static_models.append(f"{filename} (missing: {missing})")
        print(
            f"{filename}: meshes={metadata['meshes']} nodes={metadata['nodes']} "
            f"skins={metadata['skins']} animations={metadata['animations'] or 'none'}"
        )

    if failures:
        print("\nGLB validation errors:", file=sys.stderr)
        for failure in failures:
            print(f"  - {failure}", file=sys.stderr)
        return 1

    if static_models:
        print(
            f"\nReadiness: {len(static_models)} roster model(s) still need "
            "skeletons, skin weights and required animation clips."
        )
        if args.require_rigged:
            print("Release gate failed: every model needs a skin and all eight named clips.", file=sys.stderr)
            return 1
    else:
        print("\nReadiness: all roster models contain skins and animation clips.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
