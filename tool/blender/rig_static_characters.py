#!/usr/bin/env python3
"""Create reviewable humanoid rig drafts for the static KomBat GLB prototypes.

Run with Blender's bundled Python, not system Python:
  blender --background --python tool/blender/rig_static_characters.py -- \
    --input-dir assets/models/generic --output-dir assets/models/rigged-drafts

The generated rigs are heuristic starting points. Inspect deformation and animation
in Blender before shipping. Original source GLBs are never overwritten.
"""
from __future__ import annotations

import argparse
import math
import sys
from pathlib import Path

import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_MODELS = (
    "horus_egyptian_god.glb",
    "anubis_warrior.glb",
    "maasai_warrior.glb",
    "zulu_warrior.glb",
    "african_king.glb",
    "egyptian_pharaoh.glb",
)


def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input-dir", type=Path, default=ROOT / "assets/models/generic")
    parser.add_argument("--output-dir", type=Path, default=ROOT / "assets/models/rigged-drafts")
    parser.add_argument("--models", nargs="*", default=list(DEFAULT_MODELS))
    parser.add_argument("--overwrite", action="store_true")
    parser.add_argument("--weight-falloff", type=float, default=0.075,
                        help="Influence radius as a fraction of character height.")
    return parser.parse_args(argv)


def clear_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for datablocks in (bpy.data.actions, bpy.data.armatures, bpy.data.meshes, bpy.data.materials):
        for block in list(datablocks):
            if block.users == 0:
                datablocks.remove(block)


def import_character(path: Path):
    bpy.ops.import_scene.gltf(filepath=str(path))
    meshes = [obj for obj in bpy.context.scene.objects if obj.type == "MESH"]
    if not meshes:
        raise RuntimeError(f"{path.name}: import produced no mesh objects")
    bpy.context.view_layer.update()
    corners = [obj.matrix_world @ Vector(corner) for obj in meshes for corner in obj.bound_box]
    minimum = Vector((min(v.x for v in corners), min(v.y for v in corners), min(v.z for v in corners)))
    maximum = Vector((max(v.x for v in corners), max(v.y for v in corners), max(v.z for v in corners)))
    height = maximum.z - minimum.z
    if height <= 1e-5:
        raise RuntimeError(f"{path.name}: model has no usable vertical bounds")
    return meshes, minimum, maximum, height


def make_bone_specs(minimum, maximum, height):
    cx = (minimum.x + maximum.x) * 0.5
    cy = (minimum.y + maximum.y) * 0.5
    width = min(maximum.x - minimum.x, height * 0.72)
    half_shoulder = max(height * 0.105, width * 0.24)
    half_elbow = half_shoulder * 1.65
    half_wrist = half_shoulder * 2.15
    half_hip = height * 0.075
    z = lambda ratio: minimum.z + height * ratio
    point = lambda x, y, zr: Vector((cx + x, cy + y, z(zr)))
    depth = height * 0.025

    bones = {
        "root": (point(0, 0, 0.02), point(0, 0, 0.48), None),
        "pelvis": (point(0, 0, 0.46), point(0, 0, 0.56), "root"),
        "spine": (point(0, 0, 0.54), point(0, 0, 0.66), "pelvis"),
        "chest": (point(0, 0, 0.65), point(0, 0, 0.75), "spine"),
        "neck": (point(0, 0, 0.74), point(0, 0, 0.84), "chest"),
        "head": (point(0, 0, 0.82), point(0, 0, 0.98), "neck"),
    }
    for suffix, sign in (("L", 1), ("R", -1)):
        bones[f"upper_arm.{suffix}"] = (
            point(sign * half_shoulder, 0, 0.73),
            point(sign * half_elbow, 0, 0.65), "chest")
        bones[f"forearm.{suffix}"] = (
            point(sign * half_elbow, 0, 0.65),
            point(sign * half_wrist, 0, 0.57), f"upper_arm.{suffix}")
        bones[f"hand.{suffix}"] = (
            point(sign * half_wrist, 0, 0.57),
            point(sign * half_wrist, -depth, 0.52), f"forearm.{suffix}")
        bones[f"thigh.{suffix}"] = (
            point(sign * half_hip, 0, 0.49),
            point(sign * half_hip * 1.08, 0, 0.28), "pelvis")
        bones[f"shin.{suffix}"] = (
            point(sign * half_hip * 1.08, 0, 0.28),
            point(sign * half_hip * 1.08, 0, 0.075), f"thigh.{suffix}")
        bones[f"foot.{suffix}"] = (
            point(sign * half_hip * 1.08, 0, 0.075),
            point(sign * half_hip * 1.08, -height * 0.075, 0.025), f"shin.{suffix}")
    return bones


def build_armature(name, bone_specs):
    data = bpy.data.armatures.new(f"{name}_Armature")
    armature = bpy.data.objects.new(f"{name}_Rig", data)
    bpy.context.collection.objects.link(armature)
    bpy.context.view_layer.objects.active = armature
    armature.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    edit_bones = {}
    for bone_name, (head, tail, parent_name) in bone_specs.items():
        bone = data.edit_bones.new(bone_name)
        bone.head, bone.tail = head, tail
        edit_bones[bone_name] = bone
    for bone_name, (_, _, parent_name) in bone_specs.items():
        if parent_name:
            edit_bones[bone_name].parent = edit_bones[parent_name]
            edit_bones[bone_name].use_connect = False
    bpy.ops.object.mode_set(mode="OBJECT")
    armature.show_in_front = True
    return armature


def distance_to_segment(point, start, end):
    direction = end - start
    length_sq = direction.length_squared
    if length_sq <= 1e-12:
        return (point - start).length
    t = max(0.0, min(1.0, (point - start).dot(direction) / length_sq))
    return (point - (start + direction * t)).length


def bind_meshes(meshes, armature, bone_specs, height, falloff_ratio):
    radius = max(height * falloff_ratio, 1e-4)
    for obj in meshes:
        if obj.data.shape_keys:
            raise RuntimeError(f"{obj.name}: shape keys present; manual rigging required")
        groups = {name: obj.vertex_groups.new(name=name) for name in bone_specs}
        for vertex in obj.data.vertices:
            world_point = obj.matrix_world @ vertex.co
            influences = []
            for name, (head, tail, _) in bone_specs.items():
                distance = distance_to_segment(world_point, head, tail)
                weight = math.exp(-((distance / radius) ** 2))
                if weight > 1e-5:
                    influences.append((weight, name))
            influences.sort(reverse=True)
            strongest = influences[:4]
            total = sum(weight for weight, _ in strongest)
            if total <= 1e-12:
                continue
            for weight, name in strongest:
                groups[name].add([vertex.index], weight / total, "REPLACE")
        modifier = obj.modifiers.new("KomBat_AutoRig", "ARMATURE")
        modifier.object = armature
        modifier.use_vertex_groups = True
        obj.parent = armature
        obj.matrix_parent_inverse = armature.matrix_world.inverted()


def pose_key(armature, frame, rotations):
    for bone in armature.pose.bones:
        bone.rotation_mode = "XYZ"
        bone.rotation_euler = rotations.get(bone.name, (0.0, 0.0, 0.0))
        bone.keyframe_insert(data_path="rotation_euler", frame=frame)


def create_animation_actions(armature, name):
    rad = math.radians
    clips = {
        "idle": [
            (1, {"chest": (rad(-2), 0, 0), "head": (rad(1), 0, 0)}),
            (12, {"chest": (rad(2), 0, 0), "head": (rad(-1), 0, 0)}),
            (24, {"chest": (rad(-2), 0, 0), "head": (rad(1), 0, 0)}),
        ],
        "walk": [
            (1, {"upper_arm.L": (rad(-18), 0, 0), "upper_arm.R": (rad(18), 0, 0),
                 "thigh.L": (rad(22), 0, 0), "thigh.R": (rad(-22), 0, 0)}),
            (7, {"upper_arm.L": (rad(18), 0, 0), "upper_arm.R": (rad(-18), 0, 0),
                 "thigh.L": (rad(-22), 0, 0), "thigh.R": (rad(22), 0, 0)}),
            (13, {"upper_arm.L": (rad(-18), 0, 0), "upper_arm.R": (rad(18), 0, 0),
                 "thigh.L": (rad(22), 0, 0), "thigh.R": (rad(-22), 0, 0)}),
            (24, {}),
        ],
        "punch": [
            (1, {}),
            (5, {"upper_arm.L": (0, rad(-65), rad(-12)), "forearm.L": (0, rad(-35), 0),
                 "chest": (0, rad(-8), 0)}),
            (9, {"upper_arm.L": (0, rad(-8), 0)}),
            (24, {}),
        ],
        "kick": [
            (1, {}),
            (7, {"thigh.L": (rad(-55), 0, 0), "shin.L": (rad(75), 0, 0),
                 "chest": (0, rad(8), 0)}),
            (11, {"thigh.L": (rad(-25), 0, 0), "shin.L": (rad(25), 0, 0)}),
            (24, {}),
        ],
        "block": [
            (1, {"upper_arm.L": (0, rad(-35), rad(-25)), "upper_arm.R": (0, rad(-35), rad(25)),
                 "forearm.L": (0, rad(-40), 0), "forearm.R": (0, rad(-40), 0)}),
            (24, {"upper_arm.L": (0, rad(-35), rad(-25)), "upper_arm.R": (0, rad(-35), rad(25)),
                  "forearm.L": (0, rad(-40), 0), "forearm.R": (0, rad(-40), 0)}),
        ],
        "hit": [
            (1, {}),
            (4, {"chest": (rad(12), 0, rad(18)), "head": (rad(12), 0, 0)}),
            (10, {"chest": (rad(-4), 0, rad(-5))}),
            (24, {}),
        ],
        "jump": [
            (1, {}),
            (6, {"thigh.L": (rad(-25), 0, 0), "thigh.R": (rad(-25), 0, 0),
                 "shin.L": (rad(35), 0, 0), "shin.R": (rad(35), 0, 0)}),
            (14, {"thigh.L": (rad(-25), 0, 0), "thigh.R": (rad(-25), 0, 0),
                  "shin.L": (rad(35), 0, 0), "shin.R": (rad(35), 0, 0)}),
            (24, {}),
        ],
        "knockdown": [
            (1, {}),
            (10, {"root": (0, rad(72), 0), "chest": (rad(15), 0, 0),
                  "head": (rad(10), 0, 0)}),
            (24, {"root": (0, rad(88), 0), "chest": (rad(15), 0, 0)}),
        ],
    }
    armature.animation_data_create()
    for clip_name, frames in clips.items():
        action = bpy.data.actions.new(f"{name}_{clip_name}")
        armature.animation_data.action = action
        for frame, rotations in frames:
            pose_key(armature, frame, rotations)
        action.frame_range = (1, 24)
        track = armature.animation_data.nla_tracks.new()
        track.name = clip_name
        strip = track.strips.new(action.name, 1, action)
        strip.action_frame_start = 1
        strip.action_frame_end = 24
        strip.blend_type = "REPLACE"
    armature.animation_data.action = None
    bpy.context.scene.frame_start = 1
    bpy.context.scene.frame_end = 24


def export_rigged(path: Path, meshes, armature):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in meshes:
        obj.select_set(True)
    armature.select_set(True)
    bpy.context.view_layer.objects.active = armature
    bpy.ops.export_scene.gltf(
        filepath=str(path),
        export_format="GLB",
        use_selection=True,
        export_animations=True,
        export_skins=True,
        export_nla_strips=True,
        export_force_sampling=True,
        export_frame_step=1,
    )


def process_model(source: Path, destination: Path, args):
    if destination.exists() and not args.overwrite:
        raise FileExistsError(f"{destination} already exists; pass --overwrite to replace")
    clear_scene()
    meshes, minimum, maximum, height = import_character(source)
    specs = make_bone_specs(minimum, maximum, height)
    armature = build_armature(source.stem, specs)
    bind_meshes(meshes, armature, specs, height, args.weight_falloff)
    create_animation_actions(armature, source.stem)
    destination.parent.mkdir(parents=True, exist_ok=True)
    export_rigged(destination, meshes, armature)
    print(f"Exported review draft: {destination}")


def main():
    args = parse_args()
    args.output_dir.mkdir(parents=True, exist_ok=True)
    errors = []
    for filename in args.models:
        source = args.input_dir / filename
        destination = args.output_dir / filename
        if not source.is_file():
            errors.append(f"{filename}: source file missing")
            continue
        try:
            process_model(source, destination, args)
        except Exception as error:
            errors.append(f"{filename}: {type(error).__name__}: {error}")
            clear_scene()
    if errors:
        print("\nRig draft failures:", file=sys.stderr)
        for error in errors:
            print(f"  - {error}", file=sys.stderr)
        raise SystemExit(1)


if __name__ == "__main__":
    main()
