# `.blc` — Canvas

Proyek canvas editable.

## Muatan inti

- layers;
- raster/vector/pixel data;
- palette;
- physical size and mapping;

## Manifest minimum

```toml
format = "blc"
format_version = 1
id = "author:asset_name"
title = "Asset Name"
author = "Author"
license = "License-ID"
content_hash = "sha256:..."
```

## Validasi

- ID dan format version wajib valid.
- Path tidak boleh keluar container.
- Payload harus sesuai quota server.
- Referensi dependency harus eksplisit.
- File executable hanya diizinkan untuk paket yang memang mendukung kode dan tetap melalui sandbox/policy.
