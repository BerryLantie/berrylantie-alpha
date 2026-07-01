# `.blr` — Material

Definisi material visual dan gameplay.

## Muatan inti

- surface properties;
- tags;
- tool compatibility;
- render mapping;

## Manifest minimum

```toml
format = "blr"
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
