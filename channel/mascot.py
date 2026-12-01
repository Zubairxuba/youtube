"""Candle Animations mascot: blocky kid with a melting candle on his head, waving, cartoon outline.
blender -b -P mascot.py -- avatar|banner  -> mascot_avatar.png / mascot_banner.png (transparent background)"""
import math, sys
from pathlib import Path

import bpy

sys.path.insert(0, "/Users/macbookm1max/Desktop/youtube/new/lights")
import shared as S  # noqa: E402
import characters as C  # noqa: E402
from common import box, color, decal, plane, light  # noqa: E402

OUT = Path(__file__).resolve().parent
WHICH = sys.argv[-1]


def face_png():
    return OUT / "face_mascot.png"  # drawn by face.py (Blender has no PIL)


def outline(obj, width=0.035):
    """Cartoon ink line: inverted hull (solidify, flipped normals, black backface material)."""
    ink = bpy.data.materials.get("ink") or bpy.data.materials.new("ink")
    ink.use_nodes = True
    ink.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0, 0, 0, 1)
    ink.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 1.0
    ink.use_backface_culling = True
    if obj.type != "MESH" or obj.name.endswith("_face"):
        return
    obj.data.materials.append(ink)
    m = obj.modifiers.new("ink", "SOLIDIFY")
    m.thickness, m.offset, m.use_flip_normals = width, 1.0, True
    m.material_offset = len(obj.data.materials) - 1


s = S.reset(64)
s.render.resolution_x, s.render.resolution_y = (1400, 1400) if WHICH == "avatar" else (1200, 1400)
s.render.film_transparent = True
s.view_settings.view_transform = "Standard"
s.view_settings.look = "None"
s.view_settings.exposure = 0.75
w = bpy.data.worlds.new("W")
s.world = w
w.use_nodes = True
w.node_tree.nodes["Background"].inputs["Color"].default_value = (0.35, 0.4, 0.5, 1)
w.node_tree.nodes["Background"].inputs["Strength"].default_value = 1.3

j = C.make("M", "nar", (0, 0, 0), math.radians(-18))
j["root"].scale = (1, 1, 1)  # full size, so the parts below line up with make()'s unscaled numbers
bpy.context.view_layer.update()
for o in list(j["faces"].values()):
    o.hide_render = True
# recolour: dark charcoal hoodie, black pants (reads well on teal), warm skin
for o in j["root"].children_recursive:
    if o.type == "MESH" and o.data.materials:
        n = o.name
        if n.endswith(("_torso", "_sleeve", "_hood")):
            o.data.materials[0] = color("m_hoodie", (0.75, 0.2, 0.12), 0.8, fabric=True)
        elif n.endswith("_leg"):
            o.data.materials[0] = color("m_pants", (0.08, 0.08, 0.1), 0.8, fabric=True)
        elif n.endswith(("_head", "_hand")):
            o.data.materials[0] = color("m_skin", (1.0, 0.8, 0.05), 0.45)  # bright yellow cartoon skin
        elif "hair" in n:
            o.hide_render = True
neck = j["neck"]
hd = 0.5
hz = 0.62 + 0.62 + hd / 2 + 0.03
plane("M_face", (hd * 0.95, hd * 0.95), (0, -hd / 2 - 0.05, hz), (math.pi / 2, 0, 0), decal("mascot_face", face_png()), neck)
# the candle hat: wax block with drips, wick, flame (+ glow)
wax = color("m_wax", (1.0, 0.97, 0.9), 0.4, emit=0.25)
box("M_candle", (0.36, 0.36, 0.42), (0, 0.02, hz + hd / 2 + 0.21), wax, 0.04, neck)
box("M_brim", (0.62, 0.62, 0.06), (0, 0.02, hz + hd / 2 + 0.02), wax, 0.03, neck)  # melted puddle on the head
for k, (dx, dy, h) in enumerate(((-0.22, -0.26, 0.22), (0.12, -0.26, 0.3), (0.27, 0.0, 0.18))):
    box(f"M_drip{k}", (0.08, 0.06, h), (dx, dy, hz + hd / 2 - h / 2 + 0.04), wax, 0.03, neck)
box("M_wick", (0.035, 0.035, 0.1), (0, 0.02, hz + hd / 2 + 0.47), color("m_wick", (0.05, 0.04, 0.03), 0.8), 0.0, neck)
box("M_flame", (0.15, 0.15, 0.3), (0, 0.02, hz + hd / 2 + 0.66), color("m_flame", (1.0, 0.32, 0.0), 0.3, emit=2.2), 0.06, neck)
box("M_flamecore", (0.07, 0.07, 0.14), (0, -0.03, hz + hd / 2 + 0.6), color("m_core", (1.0, 0.75, 0.1), 0.3, emit=3.0), 0.03, neck)
# pose: waving right arm, head tilted, a little lean
j["r_shoulder"].rotation_euler = (math.radians(-10), math.radians(150), math.radians(10))
j["l_shoulder"].rotation_euler = (math.radians(-25), 0, math.radians(-12))
neck.rotation_euler = (math.radians(4), math.radians(-12), math.radians(8))
j["root"].rotation_euler.y = math.radians(-5)
bpy.context.view_layer.update()
for o in [j["root"], *j["root"].children_recursive]:
    if o.type == "MESH" and not o.name.startswith(("M_face", "M_flame", "M_flamecore")):
        outline(o)
light("SUN", "key", (0, 0, 10), 4.5, (1.0, 0.95, 0.88), rot=(math.radians(40), math.radians(-25), math.radians(-30)))
light("AREA", "rim", (1.5, 2.0, 2.2), 300, (1.0, 0.6, 0.25), size=2, rot=(math.radians(-60), math.radians(30), 0))
light("POINT", "flameglow", (0, -0.3, hz + 0.9), 40, (1.0, 0.6, 0.2), size=0.3)
if WHICH == "avatar":
    cam = S.shot(s, "cam", 1, 2, (0.35, -3.5, 2.0), (0.0, 0, 1.78), 50, push=0.0)
else:
    cam = S.shot(s, "cam", 1, 2, (0.3, -6.0, 1.5), (0.05, 0, 1.4), 50, push=0.0)
s.camera = cam
s.frame_set(1)
s.render.filepath = str(OUT / f"mascot_{WHICH}.png")
bpy.ops.render.render(write_still=True)
print("MASCOT DONE")
