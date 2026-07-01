# Graf Dependensi Modul

## Aturan

- Gunakan `depends` dan `optional_depends` dalam `mod.conf`.
- Jangan mengandalkan prefix folder angka untuk urutan load.
- Siklus dependency dilarang.
- Domain lain diakses melalui API atau event, bukan file internal.

```text
bl_boot
  -> bl_core
      -> bl_events
      -> bl_registry
      -> bl_schema
      -> bl_storage
      -> bl_settings
          -> bl_migrate
              -> bl_acl
              -> bl_audit
                  -> domain mods
                      -> content packs
                          -> bl_finalize
```

## Contoh `mod.conf`

```ini
name = bl_handlink
title = BerryLantie HandLink
description = Consent-based paired movement.
depends = bl_core, bl_events, bl_consent, bl_avatar, bl_animation
optional_depends = bl_trace, bl_photo, bl_party
```

## Larangan

- `bl_animals` tidak boleh `dofile()` file dari `bl_property`.
- `bl_ui` tidak boleh mengubah inventory tanpa command/service.
- Content pack tidak boleh menulis ke storage domain secara langsung.
