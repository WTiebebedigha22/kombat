#!/usr/bin/env python3
"""Generate six original, stylised low-poly mythic fighter GLBs with Blender.

These are original fantasy interpretations, not ethnographic reconstructions.
Run: blender --background --python tool/blender/generate_original_roster.py
"""
from pathlib import Path
import bpy, math
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets/models/original"
OUT.mkdir(parents=True, exist_ok=True)

def mat(name, color, metallic=0.0, roughness=0.55, emission=0.0):
    m = bpy.data.materials.new(name); m.diffuse_color = (*color, 1)
    m.use_nodes = True
    bs = m.node_tree.nodes.get("Principled BSDF")
    bs.inputs["Base Color"].default_value = (*color, 1)
    bs.inputs["Metallic"].default_value = metallic
    bs.inputs["Roughness"].default_value = roughness
    if emission:
        bs.inputs["Emission Color"].default_value = (*color, 1)
        bs.inputs["Emission Strength"].default_value = emission
    return m

SKIN = mat("Warm umber skin", (0.24,0.105,0.055))
SKIN2 = mat("Deep bronze skin", (0.12,0.055,0.035))
GOLD = mat("Hammered gold", (0.83,0.52,0.12), .72, .27)
IVORY = mat("Warm ivory", (0.91,0.83,0.64))
RED = mat("Royal vermilion", (0.58,0.035,0.045))
YELLOW = mat("River gold silk", (0.94,0.61,0.08))
PURPLE = mat("Storm indigo", (0.19,0.10,0.42))
TEAL = mat("Deep lagoon", (0.02,0.34,0.38), .25)
BLUE = mat("Midnight blue", (0.045,0.10,0.24))
BLACK = mat("Obsidian", (0.025,0.022,0.03), .25)
WHITE = mat("Pale cloth", (0.82,0.79,0.70))
GREEN = mat("Jade", (0.08,0.42,0.24), .35)
ORANGE = mat("Copper", (0.65,0.25,0.09), .65)
SILVER = mat("Silver", (0.55,0.63,0.69), .8)
GLOW = mat("Spirit glow", (0.08,0.72,0.92), .25, .2, 1.8)

parts = []
def use(obj, material, name):
    obj.name = name
    if material: obj.data.materials.append(material)
    parts.append(obj); return obj

def sphere(name, loc, scale, material, ico=False):
    if ico: bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=1, location=loc)
    else: bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=10, radius=1, location=loc)
    o=bpy.context.object; o.scale=scale; return use(o,material,name)

def cylinder(name, a, b, radius, material, vertices=10, radius2=None):
    a,b=Vector(a),Vector(b); d=b-a
    bpy.ops.mesh.primitive_cone_add(vertices=vertices, radius1=radius,
        radius2=radius if radius2 is None else radius2, depth=d.length,
        end_fill_type='NGON', location=(a+b)/2)
    o=bpy.context.object; o.rotation_mode='QUATERNION'; o.rotation_quaternion=d.to_track_quat('Z','Y')
    return use(o,material,name)

def torus(name, loc, major, minor, material, rotation=None):
    bpy.ops.mesh.primitive_torus_add(major_segments=16, minor_segments=6,
        major_radius=major, minor_radius=minor, location=loc)
    o=bpy.context.object
    if rotation: o.rotation_euler=rotation
    return use(o,material,name)

def box(name, loc, scale, material, bevel=0.06):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    o=bpy.context.object; o.scale=scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel:
        mod=o.modifiers.new("Soft bevel","BEVEL"); mod.width=bevel; mod.segments=2
        o.modifiers.new("Weighted normals","WEIGHTED_NORMAL")
    return use(o,material,name)

def limb(name, a, b, radius, material):
    return cylinder(name,a,b,radius,material,12,radius*.78)

def humanoid(name, outfit, skin=SKIN, height=3.0):
    global parts; parts=[]
    # feet, legs, torso, arms, head, hands; all meshes become one static sculpt-like GLB.
    sphere("left boot",(-.28,0,.13),(.23,.42,.15),BLACK)
    sphere("right boot",(.28,0,.13),(.23,.42,.15),BLACK)
    limb("left shin",(-.28,0,.25),(-.25,0,.85),.16,outfit)
    limb("right shin",(.28,0,.25),(.25,0,.85),.16,outfit)
    sphere("left knee",(-.25,0,.84),(.18,.18,.17),GOLD)
    sphere("right knee",(.25,0,.84),(.18,.18,.17),GOLD)
    limb("left thigh",(-.25,0,.9),(-.22,0,1.48),.22,skin)
    limb("right thigh",(.25,0,.9),(.22,0,1.48),.22,skin)
    sphere("pelvis",(0,0,1.42),(.48,.3,.32),outfit)
    sphere("torso",(0,0,1.93),(.53,.31,.67),outfit)
    box("waist sash",(0,-.02,1.52),(1.02,.66,.13),GOLD,.035)
    sphere("neck",(0,0,2.55),(.17,.18,.22),skin)
    sphere("head",(0,0,2.82),(.34,.31,.43),skin)
    sphere("left ear",(-.34,0,2.83),(.09,.08,.15),skin)
    sphere("right ear",(.34,0,2.83),(.09,.08,.15),skin)
    sphere("left eye",(-.12,-.285,2.9),(.045,.025,.04),IVORY)
    sphere("right eye",(.12,-.285,2.9),(.045,.025,.04),IVORY)
    sphere("left pupil",(-.12,-.309,2.9),(.018,.012,.025),BLACK)
    sphere("right pupil",(.12,-.309,2.9),(.018,.012,.025),BLACK)
    limb("left upper arm",(-.48,0,2.35),(-.72,0,1.9),.17,skin)
    limb("right upper arm",(.48,0,2.35),(.72,0,1.9),.17,skin)
    sphere("left shoulder",(-.49,0,2.34),(.23,.25,.23),outfit)
    sphere("right shoulder",(.49,0,2.34),(.23,.25,.23),outfit)
    limb("left forearm",(-.72,0,1.9),(-.78,-.02,1.55),.13,skin)
    limb("right forearm",(.72,0,1.9),(.78,-.02,1.55),.13,skin)
    sphere("left fist",(-.78,-.02,1.5),(.16,.15,.16),skin)
    sphere("right fist",(.78,-.02,1.5),(.16,.15,.16),skin)
    # Tunic panel and shoulder ornaments create a layered, readable silhouette.
    box("chest emblem",(0,-.315,2.04),(.24,.035,.42),GOLD,.025)
    torus("neck torque",(0,0,2.54),.22,.045,GOLD)
    return parts

def skirt(material, width=.72):
    cylinder("layered robe",(0,0,1.38),(0,0,.45),width,material,16,width*.72)
    for z in (.62,.82):
        torus("robe hem",(0,0,z),width*(z/.9),.035,GOLD)

def crown(points, material=GOLD):
    for x,z,r in points:
        sphere("crown jewel",(x,-.01,z),(r,r*.7,r*1.3),material,True)
    torus("crown band",(0,0,3.12),.32,.055,material)

def staff(name, material, x=.95, z0=.45, z1=2.95):
    cylinder(name,(x,.02,z0),(x,.02,z1),.045,material,10)
    sphere(name+" pommel",(x,.02,z1),(.13,.13,.16),GOLD,True)

def create_sango():
    humanoid("Sango",RED)
    skirt(RED,.68); crown([(-.2,3.38,.12),(0,3.5,.16),(.2,3.38,.12)])
    # Oshe: double-headed axe silhouette, a royal thunder emblem.
    cylinder("Oshe handle",(.95,0,.65),(.95,0,2.75),.055,ORANGE)
    for z in (2.48,):
        cylinder("Oshe axe left",(.95,0,z),(.66,0,z+.2),.13,GOLD,6,.02)
        cylinder("Oshe axe right",(.95,0,z), (1.24,0,z+.2),.13,GOLD,6,.02)
    for x in (-.45,.45):
        torus("arm bracelet",(x,0,1.85),.16,.035,GOLD,(0,math.pi/2,0))
    return "sango"

def create_oshun():
    humanoid("Oshun",YELLOW,SKIN2); skirt(YELLOW,.82)
    # Layered bead collars and fan/mirror held as distinct silhouette elements.
    for r in (.24,.31,.38): torus("bead collar",(0,-.02,2.48),r,.025,GOLD)
    for i in range(7):
        a=math.pi*i/6
        cylinder("fan rib",(.9,-.05,1.52),(.9+math.cos(a)*.42,-.05,1.52+math.sin(a)*.58),.018,GOLD,6)
    sphere("gold mirror",(.9,-.08,2.16),(.23,.05,.29),GOLD)
    crown([(-.2,3.35,.1),(0,3.43,.13),(.2,3.35,.1)])
    for z in (1.1,1.3,1.7): torus("anklet",(0,0,z),.28,.018,GOLD)
    return "oshun"

def create_oya():
    humanoid("Oya",PURPLE,SKIN2); skirt(PURPLE,.7)
    # Wind-swept mantle ribbons and a pair of short ceremonial blades.
    for i in range(5):
        x=-.55+i*.27
        limb("wind mantle",(x,.12,2.48),(x-.18,.32,3.05+(i%2)*.18),.045,PURPLE)
    for x in (-.95,.95):
        cylinder("storm blade",(x,0,1.35),(x,0,2.15),.045,SILVER,8)
        sphere("blade guard",(x,0,1.45),(.14,.08,.05),GOLD)
    crown([(-.24,3.34,.1),(0,3.47,.14),(.24,3.34,.1)],ORANGE)
    torus("waist beads",(0,0,1.55),.5,.035,ORANGE)
    return "oya"

def create_anansi():
    humanoid("Anansi",BLACK,SKIN); skirt(ORANGE,.58)
    # Four articulated-looking spider appendages are sculptural accessories, not rigged limbs.
    for side in (-1,1):
        for i in range(2):
            z=2.15-i*.34; x=side*.42
            p1=(side*.48,.08,z); p2=(side*.95,.12,z+.22); p3=(side*1.18,.02,z-.12)
            limb("spider leg upper",p1,p2,.07,ORANGE); limb("spider leg lower",p2,p3,.055,BLACK)
            sphere("spider joint",p2,(.09,.09,.09),GOLD,True)
    sphere("spider sigil",(0,-.34,2.04),(.19,.04,.22),GOLD,True)
    crown([(-.18,3.34,.09),(0,3.4,.1),(.18,3.34,.09)],ORANGE)
    for i in range(5):
        sphere("woven bead",(-.3+i*.15,-.35,1.72),(.045,.035,.06),YELLOW,True)
    return "anansi"

def create_mami():
    humanoid("Mami Wata",TEAL,SKIN2); skirt(TEAL,.86)
    # Shell crown, scaled mantle and a curling serpent motif.
    for i in range(9):
        x=-.42+i*.105
        sphere("shell scale",(x,-.31,2.18+math.sin(i*.7)*.1),(.07,.045,.09),SILVER,True)
    torus("shell crown",(0,0,3.22),.32,.07,GOLD)
    for i in range(5):
        a=math.pi*i/4
        sphere("crown shell",(math.cos(a)*.27,0,3.25+math.sin(a)*.12),(.09,.07,.16),IVORY,True)
    # Coiled water-serpent motif to one side.
    for i in range(14):
        a=i*math.pi*1.5/13
        sphere("serpent coil",(.92+math.cos(a)*(.22+i*.012),.05,1.1+math.sin(a)*(.22+i*.012)),(.11,.12,.11),GREEN,True)
    sphere("serpent head",(1.18,.02,1.42),(.16,.14,.12),GREEN)
    return "mami_wata"

def create_nana():
    humanoid("Nana Buluku",BLUE,SKIN2); skirt(BLUE,.84)
    # Layered elder mantle, moon disk and ceremonial staff.
    for z,r in ((2.48,.43),(2.34,.5),(2.2,.55)):
        torus("mantle collar",(0,0,z),r,.06,IVORY)
    staff("primordial staff",ORANGE,.96,.4,2.95)
    sphere("moon disk",(0,-.36,2.04),(.24,.055,.24),GOLD,True)
    sphere("moon inset",(0,-.42,2.04),(.14,.035,.14),GLOW,True)
    crown([(-.22,3.35,.09),(0,3.44,.13),(.22,3.35,.09)],SILVER)
    for x in (-.52,.52):
        torus("elder wrist ring",(x,0,1.72),.15,.04,SILVER,(0,math.pi/2,0))
    return "nana_buluku"

BUILDERS = {
    "sango": create_sango, "oshun": create_oshun, "oya": create_oya,
    "anansi": create_anansi, "mami_wata": create_mami, "nana_buluku": create_nana,
}

def export_one(key, builder):
    bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
    parts.clear()
    builder()
    bpy.ops.object.select_all(action='DESELECT')
    for obj in parts: obj.select_set(True)
    bpy.context.view_layer.objects.active=parts[0]
    bpy.ops.object.join()
    merged=bpy.context.object; merged.name=f"KomBat_{key}"
    # Apply scale and recenter origin at floor centre.
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    bpy.context.scene.cursor.location=(0,0,0)
    bpy.ops.object.origin_set(type='ORIGIN_CURSOR')
    out=OUT/f"{key}.glb"
    bpy.ops.export_scene.gltf(filepath=str(out), export_format='GLB',
        use_selection=True, export_apply=True, export_materials='EXPORT',
        export_yup=True)
    print(f"Generated {out} ({out.stat().st_size:,} bytes)")

def main():
    for key,builder in BUILDERS.items(): export_one(key,builder)

if __name__ == "__main__": main()
