# berry_wateringcan

Converted from `VanillaWateringCans.zip`.

## Files

- `models/berry_wateringcan.obj`
- `models/berry_wateringcan_empty.obj`
- `models/berry_wateringcan_full.obj`
- PNG textures for empty/full and copper/gold/diamond/netherite variants
- `converted/berry_wateringcan_uv_report.json`
- `tools/mcjson_to_luanti_obj.py`

## Install

Copy this folder to:

```text
games/berrylantie/mods/berry_wateringcan/
```

Then enable the mod.

## Items

```text
/ giveme berry_wateringcan:empty
/ giveme berry_wateringcan:full
/ giveme berry_wateringcan:copper_empty
/ giveme berry_wateringcan:copper_full
/ giveme berry_wateringcan:gold_empty
/ giveme berry_wateringcan:gold_full
/ giveme berry_wateringcan:diamond_empty
/ giveme berry_wateringcan:diamond_full
/ giveme berry_wateringcan:netherite_empty
/ giveme berry_wateringcan:netherite_full
```

Without the space after `/`:

```text
/giveme berry_wateringcan:full
```

## Preview OBJ

```text
/berry_wateringcan_preview
```

## Notes

Luanti item definitions do not generally take a custom OBJ mesh directly as a
simple tool field, so this package registers the cans as mesh drawtype nodes
that behave like single-stack watering-can items. The OBJ is also available for
entity previews and other custom uses.

Empty can: point at water and use/place to fill.
Full can: point at crops/soil/plants and use/place to water.
