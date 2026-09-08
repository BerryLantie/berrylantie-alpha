#!/usr/bin/env python3
"""Minecraft block/item JSON to Luanti OBJ converter.

Minimal converter for block model JSON elements:
- applies element rotation
- converts 0..16 model coords to Luanti OBJ mesh units
- converts 0..16 UV coords to normalized OBJ vt
- triangulates quads

Usage:
    python mcjson_to_luanti_obj.py 3d_watering_can.json berry_wateringcan.obj
"""
import json, math, sys

def rotate_point(p, rot):
    if not rot:
        return p
    angle = math.radians(rot.get("angle", 0))
    if abs(angle) < 1e-12:
        return p
    axis = rot.get("axis", "y")
    ox, oy, oz = rot.get("origin", [0, 0, 0])
    x, y, z = p[0] - ox, p[1] - oy, p[2] - oz
    c, s = math.cos(angle), math.sin(angle)
    if axis == "x":
        y, z = y * c - z * s, y * s + z * c
    elif axis == "y":
        x, z = x * c + z * s, -x * s + z * c
    elif axis == "z":
        x, y = x * c - y * s, x * s + y * c
    return [x + ox, y + oy, z + oz]

def luanti_point(p, scale=10/16):
    return [(p[0] - 8) * scale, (p[1] - 8) * scale, (p[2] - 8) * scale]

def vt(u, v):
    return [u / 16.0, 1.0 - (v / 16.0)]

def face_vertices(frm, to, face):
    x1, y1, z1 = frm
    x2, y2, z2 = to
    maps = {
        "north": [[x2,y1,z1],[x1,y1,z1],[x1,y2,z1],[x2,y2,z1]],
        "south": [[x1,y1,z2],[x2,y1,z2],[x2,y2,z2],[x1,y2,z2]],
        "west":  [[x1,y1,z1],[x1,y1,z2],[x1,y2,z2],[x1,y2,z1]],
        "east":  [[x2,y1,z2],[x2,y1,z1],[x2,y2,z1],[x2,y2,z2]],
        "up":    [[x1,y2,z1],[x1,y2,z2],[x2,y2,z2],[x2,y2,z1]],
        "down":  [[x1,y1,z2],[x1,y1,z1],[x2,y1,z1],[x2,y1,z2]],
    }
    return maps[face]

def uv_for_face(fd):
    u1, v1, u2, v2 = fd.get("uv", [0,0,16,16])
    return [vt(u1,v2), vt(u2,v2), vt(u2,v1), vt(u1,v1)]

def convert(model):
    vertices, uvs, faces = [], [], []
    for elem in model["elements"]:
        frm, to, rot = elem["from"], elem["to"], elem.get("rotation")
        for face_name, fd in elem["faces"].items():
            verts = [luanti_point(rotate_point(v, rot)) for v in face_vertices(frm, to, face_name)]
            tex = uv_for_face(fd)
            vi, ti = [], []
            for v, t in zip(verts, tex):
                vertices.append(v); vi.append(len(vertices))
                uvs.append(t); ti.append(len(uvs))
            faces.append([(vi[0],ti[0]),(vi[1],ti[1]),(vi[2],ti[2])])
            faces.append([(vi[0],ti[0]),(vi[2],ti[2]),(vi[3],ti[3])])
    return vertices, uvs, faces

def write_obj(path, vertices, uvs, faces):
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write("# Converted Minecraft JSON to Luanti OBJ\n")
        f.write("o berry_wateringcan\n")
        for x,y,z in vertices:
            f.write(f"v {x:.6f} {y:.6f} {z:.6f}\n")
        for u,v in uvs:
            f.write(f"vt {u:.6f} {v:.6f}\n")
        f.write("usemtl texture0\n")
        for tri in faces:
            f.write("f " + " ".join(f"{vi}/{ti}" for vi,ti in tri) + "\n")

if __name__ == "__main__":
    if len(sys.argv) != 3:
        print(__doc__)
        sys.exit(2)
    with open(sys.argv[1], "r", encoding="utf-8") as f:
        model = json.load(f)
    write_obj(sys.argv[2], *convert(model))
