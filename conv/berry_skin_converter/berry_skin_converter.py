#!/usr/bin/env python3
"""Convert a Minecraft-style skin PNG into a Luanti-compatible static OBJ mesh.

The generated OBJ uses one texture slot and no MTL file because Luanti's OBJ
loader does not support MTL files. The PNG is copied/normalized beside the OBJ.

Supported inputs:
- 64x64 modern skins and integer HD multiples (128x128, 256x256, ...)
- 64x32 legacy skins and integer HD multiples (expanded to modern layout)
- classic/Steve (4-pixel arms) and slim/Alex (3-pixel arms)

OBJ is static. For animated player/NPC models, convert the result to glTF/B3D
and rig it in Blender or another 3D editor.
"""
from __future__ import annotations

import argparse
import json
import math
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Dict, Iterable, List, Literal, Sequence, Tuple

from PIL import Image

ModelType = Literal["classic", "slim"]
FaceName = Literal["right", "left", "top", "bottom", "front", "back"]


class SkinFormatError(ValueError):
    """Raised when the input image is not a supported skin atlas."""


@dataclass(frozen=True)
class Rect:
    x: float
    y: float
    w: float
    h: float


@dataclass(frozen=True)
class PartSpec:
    name: str
    center: Tuple[float, float, float]
    size_px: Tuple[float, float, float]
    uv_origin: Tuple[int, int]
    overlay: bool = False
    expand_px: float = 0.0


class ObjBuilder:
    """Small OBJ writer that emits triangles, UVs and flat normals."""

    def __init__(self, texture_width: int, texture_height: int) -> None:
        self.texture_width = texture_width
        self.texture_height = texture_height
        self.lines: List[str] = [
            "# Berry Skin Converter - Luanti static mesh",
            "# One texture slot; assign the generated PNG from Lua.",
            "# OBJ has no animation and intentionally has no MTL reference.",
            "o berry_skin",
            "s off",
        ]
        self.vertex_count = 0
        self.uv_count = 0
        self.normal_count = 0
        self.triangle_count = 0

    @staticmethod
    def _fmt(value: float) -> str:
        if abs(value) < 1e-10:
            value = 0.0
        text = f"{value:.8f}".rstrip("0").rstrip(".")
        return text if "." in text else text + ".0"

    def _uv(self, px: float, py: float) -> Tuple[float, float]:
        # Standard OBJ uses V-up. Luanti flips V during import, which preserves
        # the conventional top-left-origin PNG atlas orientation.
        return px / self.texture_width, 1.0 - py / self.texture_height

    def add_face(
        self,
        part_name: str,
        face_name: FaceName,
        vertices_tl_bl_br_tr: Sequence[Tuple[float, float, float]],
        rect: Rect,
        normal: Tuple[float, float, float],
    ) -> None:
        if len(vertices_tl_bl_br_tr) != 4:
            raise ValueError("A quad face requires exactly four vertices")

        self.lines.append(f"# {part_name}:{face_name}")
        for x, y, z in vertices_tl_bl_br_tr:
            self.lines.append(f"v {self._fmt(x)} {self._fmt(y)} {self._fmt(z)}")
        v0 = self.vertex_count + 1
        self.vertex_count += 4

        uv_pixels = (
            (rect.x, rect.y),
            (rect.x, rect.y + rect.h),
            (rect.x + rect.w, rect.y + rect.h),
            (rect.x + rect.w, rect.y),
        )
        for px, py in uv_pixels:
            u, v = self._uv(px, py)
            self.lines.append(f"vt {self._fmt(u)} {self._fmt(v)}")
        t0 = self.uv_count + 1
        self.uv_count += 4

        nx, ny, nz = normal
        self.lines.append(f"vn {self._fmt(nx)} {self._fmt(ny)} {self._fmt(nz)}")
        n = self.normal_count + 1
        self.normal_count += 1

        # Vertices are TL, BL, BR, TR as seen from outside the face.
        self.lines.append(f"f {v0}/{t0}/{n} {v0+1}/{t0+1}/{n} {v0+2}/{t0+2}/{n}")
        self.lines.append(f"f {v0}/{t0}/{n} {v0+2}/{t0+2}/{n} {v0+3}/{t0+3}/{n}")
        self.triangle_count += 2

    def add_box(
        self,
        part: PartSpec,
        pixel_unit: float,
        skin_scale: int,
    ) -> None:
        cx, cy, cz = part.center
        width_px, height_px, depth_px = part.size_px
        expand = part.expand_px

        half_w = (width_px / 2.0 + expand) * pixel_unit
        half_h = (height_px / 2.0 + expand) * pixel_unit
        half_d = (depth_px / 2.0 + expand) * pixel_unit

        xmin, xmax = cx - half_w, cx + half_w
        ymin, ymax = cy - half_h, cy + half_h
        zmin, zmax = cz - half_d, cz + half_d

        # Each tuple is top-left, bottom-left, bottom-right, top-right when
        # looking directly at the outside of that face.
        face_vertices: Dict[FaceName, Sequence[Tuple[float, float, float]]] = {
            "front": ((xmin, ymax, zmax), (xmin, ymin, zmax), (xmax, ymin, zmax), (xmax, ymax, zmax)),
            "back": ((xmax, ymax, zmin), (xmax, ymin, zmin), (xmin, ymin, zmin), (xmin, ymax, zmin)),
            "right": ((xmax, ymax, zmax), (xmax, ymin, zmax), (xmax, ymin, zmin), (xmax, ymax, zmin)),
            "left": ((xmin, ymax, zmin), (xmin, ymin, zmin), (xmin, ymin, zmax), (xmin, ymax, zmax)),
            "top": ((xmin, ymax, zmin), (xmin, ymax, zmax), (xmax, ymax, zmax), (xmax, ymax, zmin)),
            "bottom": ((xmin, ymin, zmax), (xmin, ymin, zmin), (xmax, ymin, zmin), (xmax, ymin, zmax)),
        }
        normals: Dict[FaceName, Tuple[float, float, float]] = {
            "front": (0.0, 0.0, 1.0),
            "back": (0.0, 0.0, -1.0),
            "right": (1.0, 0.0, 0.0),
            "left": (-1.0, 0.0, 0.0),
            "top": (0.0, 1.0, 0.0),
            "bottom": (0.0, -1.0, 0.0),
        }

        u, v = part.uv_origin
        # UV dimensions are in base 64x64 pixels and then scaled for HD skins.
        rects = skin_box_uv_rects(u, v, width_px, height_px, depth_px)
        for face in ("right", "left", "top", "bottom", "front", "back"):
            r = rects[face]
            scaled = Rect(r.x * skin_scale, r.y * skin_scale, r.w * skin_scale, r.h * skin_scale)
            self.add_face(part.name, face, face_vertices[face], scaled, normals[face])

    def build(self) -> str:
        self.lines.insert(4, f"# triangles={self.triangle_count} vertices={self.vertex_count}")
        return "\n".join(self.lines) + "\n"


def skin_box_uv_rects(u: int, v: int, width: float, height: float, depth: float) -> Dict[FaceName, Rect]:
    """Return Minecraft skin box UV rectangles.

    Layout matches the conventional skin box unwrap used by Minecraft viewers:
    top/bottom on the first row, then left/front/right/back on the second row.
    """
    return {
        "top": Rect(u + depth, v, width, depth),
        "bottom": Rect(u + depth + width, v, width, depth),
        "left": Rect(u, v + depth, depth, height),
        "front": Rect(u + depth, v + depth, width, height),
        "right": Rect(u + depth + width, v + depth, depth, height),
        "back": Rect(u + depth * 2 + width, v + depth, width, height),
    }


def _validate_dimensions(image: Image.Image) -> Tuple[int, bool]:
    width, height = image.size
    if width < 64 or width % 64 != 0:
        raise SkinFormatError(
            f"Lebar skin harus 64 atau kelipatan 64; ditemukan {width}x{height}."
        )
    scale = width // 64
    modern = height == 64 * scale
    legacy = height == 32 * scale
    if not (modern or legacy):
        raise SkinFormatError(
            "Rasio skin harus 1:1 modern (64x64) atau 2:1 legacy (64x32), "
            f"termasuk kelipatan HD; ditemukan {width}x{height}."
        )
    return scale, legacy


def _copy_face_mirrored(
    source: Image.Image,
    destination: Image.Image,
    src_rect: Rect,
    dst_rect: Rect,
    scale: int,
) -> None:
    box = (
        int(src_rect.x * scale),
        int(src_rect.y * scale),
        int((src_rect.x + src_rect.w) * scale),
        int((src_rect.y + src_rect.h) * scale),
    )
    region = source.crop(box).transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    expected = (int(dst_rect.w * scale), int(dst_rect.h * scale))
    if region.size != expected:
        region = region.resize(expected, Image.Resampling.NEAREST)
    destination.paste(region, (int(dst_rect.x * scale), int(dst_rect.y * scale)))


def expand_legacy_skin(image: Image.Image, scale: int) -> Image.Image:
    """Expand a 64x32 legacy skin to 64x64 and mirror right limbs to left."""
    output = Image.new("RGBA", (64 * scale, 64 * scale), (0, 0, 0, 0))
    output.paste(image.convert("RGBA"), (0, 0))

    right_leg = skin_box_uv_rects(0, 16, 4, 12, 4)
    left_leg = skin_box_uv_rects(16, 48, 4, 12, 4)
    right_arm = skin_box_uv_rects(40, 16, 4, 12, 4)
    left_arm = skin_box_uv_rects(32, 48, 4, 12, 4)

    mirror_face = {
        "left": "right",
        "right": "left",
        "front": "front",
        "back": "back",
        "top": "top",
        "bottom": "bottom",
    }
    for dst_face, src_face in mirror_face.items():
        _copy_face_mirrored(image, output, right_leg[src_face], left_leg[dst_face], scale)
        _copy_face_mirrored(image, output, right_arm[src_face], left_arm[dst_face], scale)
    return output


def normalize_skin(image: Image.Image) -> Tuple[Image.Image, int, bool]:
    scale, legacy = _validate_dimensions(image)
    rgba = image.convert("RGBA")
    if legacy:
        rgba = expand_legacy_skin(rgba, scale)
    return rgba, scale, legacy


def detect_model_type(image: Image.Image, scale: int) -> ModelType:
    """Best-effort classic/slim detection using the unused slim-arm strips.

    Correct slim skins leave two base-layer strips transparent. Since creators
    occasionally put data in unused pixels, callers can override this with
    --model classic or --model slim.
    """
    alpha = image.getchannel("A")
    regions = [
        (54, 20, 56, 32),  # right arm base, unused by 3px arm
        (46, 52, 48, 64),  # left arm base, unused by 3px arm
    ]
    transparent = 0
    total = 0
    for x1, y1, x2, y2 in regions:
        crop = alpha.crop((x1 * scale, y1 * scale, x2 * scale, y2 * scale))
        values = crop.tobytes()
        total += len(values)
        transparent += sum(1 for value in values if value <= 8)
    return "slim" if total and transparent / total >= 0.95 else "classic"


def make_part_specs(model_type: ModelType, include_overlay: bool, pixel_unit: float) -> List[PartSpec]:
    arm_width = 3 if model_type == "slim" else 4

    # Coordinates are expressed in model units. 32 skin pixels map to the
    # requested entity height. The object origin is at the feet.
    def c(px: float, py: float, pz: float = 0.0) -> Tuple[float, float, float]:
        return px * pixel_unit, py * pixel_unit, pz * pixel_unit

    specs = [
        PartSpec("head", c(0, 28), (8, 8, 8), (0, 0)),
        PartSpec("body", c(0, 18), (8, 12, 4), (16, 16)),
        PartSpec("right_arm", c(-4 - arm_width / 2, 18), (arm_width, 12, 4), (40, 16)),
        PartSpec("left_arm", c(4 + arm_width / 2, 18), (arm_width, 12, 4), (32, 48)),
        PartSpec("right_leg", c(-2, 6), (4, 12, 4), (0, 16)),
        PartSpec("left_leg", c(2, 6), (4, 12, 4), (16, 48)),
    ]
    if include_overlay:
        specs.extend(
            [
                PartSpec("head_outer", c(0, 28), (8, 8, 8), (32, 0), True, 0.5),
                PartSpec("body_outer", c(0, 18), (8, 12, 4), (16, 32), True, 0.25),
                PartSpec("right_arm_outer", c(-4 - arm_width / 2, 18), (arm_width, 12, 4), (40, 32), True, 0.25),
                PartSpec("left_arm_outer", c(4 + arm_width / 2, 18), (arm_width, 12, 4), (48, 48), True, 0.25),
                PartSpec("right_leg_outer", c(-2, 6), (4, 12, 4), (0, 32), True, 0.25),
                PartSpec("left_leg_outer", c(2, 6), (4, 12, 4), (0, 48), True, 0.25),
            ]
        )
    return specs


def convert_skin(
    input_path: Path,
    output_dir: Path,
    output_name: str | None = None,
    model: Literal["auto", "classic", "slim"] = "auto",
    entity_height_units: float = 18.0,
    include_overlay: bool = True,
) -> Dict[str, object]:
    if not math.isfinite(entity_height_units) or entity_height_units <= 0:
        raise ValueError("entity_height_units harus lebih besar dari nol")
    output_dir.mkdir(parents=True, exist_ok=True)

    with Image.open(input_path) as loaded:
        normalized, skin_scale, legacy = normalize_skin(loaded)

    detected = detect_model_type(normalized, skin_scale)
    model_type: ModelType = detected if model == "auto" else model
    name = output_name or input_path.stem
    safe_name = "".join(ch if ch.isalnum() or ch in "-_" else "_" for ch in name).strip("_")
    if not safe_name:
        safe_name = "skin"

    texture_path = output_dir / f"{safe_name}.png"
    obj_path = output_dir / f"{safe_name}.obj"
    metadata_path = output_dir / f"{safe_name}.json"

    normalized.save(texture_path, format="PNG", optimize=True)

    pixel_unit = entity_height_units / 32.0
    builder = ObjBuilder(*normalized.size)
    for part in make_part_specs(model_type, include_overlay, pixel_unit):
        builder.add_box(part, pixel_unit, skin_scale)
    obj_path.write_text(builder.build(), encoding="utf-8", newline="\n")

    metadata: Dict[str, object] = {
        "format": "BerryLuantiSkinOBJ",
        "version": 1,
        "source": str(input_path),
        "source_was_legacy": legacy,
        "texture_size": list(normalized.size),
        "skin_scale": skin_scale,
        "model_type": model_type,
        "auto_detected_model_type": detected,
        "outer_layer": include_overlay,
        "entity_height_obj_units": entity_height_units,
        "luanti_height_nodes": entity_height_units / 10.0,
        "obj": obj_path.name,
        "texture": texture_path.name,
        "triangles": builder.triangle_count,
        "vertices": builder.vertex_count,
        "notes": [
            "Luanti OBJ tidak menggunakan file MTL; pasang PNG melalui properti textures di Lua.",
            "OBJ bersifat statis dan tidak menyimpan rig atau animasi.",
        ],
    }
    metadata_path.write_text(json.dumps(metadata, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    return {
        "obj": obj_path,
        "texture": texture_path,
        "metadata": metadata_path,
        "data": metadata,
    }


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Konversi skin Minecraft PNG menjadi OBJ statis + PNG untuk Luanti."
    )
    parser.add_argument("input", type=Path, help="Skin PNG 64x64/64x32 atau kelipatan HD")
    parser.add_argument("-o", "--output-dir", type=Path, default=Path("output"), help="Direktori output")
    parser.add_argument("-n", "--name", help="Nama dasar file output")
    parser.add_argument(
        "--model",
        choices=("auto", "classic", "slim"),
        default="auto",
        help="Tipe lengan. Auto memakai heuristik strip transparan.",
    )
    parser.add_argument(
        "--height",
        type=float,
        default=18.0,
        help="Tinggi OBJ dalam unit mesh Luanti (default 18 = 1,8 node untuk entity)",
    )
    parser.add_argument("--no-overlay", action="store_true", help="Jangan buat layer topi/jaket/lengan/celana luar")
    return parser


def main(argv: Sequence[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    try:
        result = convert_skin(
            args.input,
            args.output_dir,
            args.name,
            args.model,
            args.height,
            not args.no_overlay,
        )
    except (OSError, SkinFormatError, ValueError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 2

    data = result["data"]
    print(f"Model   : {data['model_type']} (auto={data['auto_detected_model_type']})")
    print(f"OBJ     : {result['obj']}")
    print(f"Texture : {result['texture']}")
    print(f"Metadata: {result['metadata']}")
    print(f"Mesh    : {data['triangles']} triangles, {data['vertices']} vertices")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
