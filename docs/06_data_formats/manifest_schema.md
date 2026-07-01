# Manifest Schema

Contoh umum:

```toml
format = "blb"
format_version = 1
schema_version = 1
id = "archanaberry:oak_cottage"
title = "Oak Cottage"
author = "Archana Berry"
license = "CC-BY-4.0"
created_at = "2026-06-29T00:00:00Z"
engine_min = "5.8"
berry_api_min = 1
content_hash = "sha256:..."

[dimensions]
x = 20
y = 12
z = 18

[dependencies]
assets = ["berry:oak_material@^1", "berry:clear_glass@^1"]

[permissions]
redistribution = true
derivatives = true
commercial = false
```

Unknown field dipertahankan saat round-trip bila memungkinkan. Parser menolak duplicate key, invalid UTF-8, path traversal, dan size overflow.
