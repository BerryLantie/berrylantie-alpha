# Quickstart Pengembang

## Mod minimum

```text
bl_boot -> bl_core -> bl_events -> bl_registry -> bl_storage -> bl_settings -> bl_finalize
```

Setelah kernel stabil, aktifkan:

```text
bl_theme -> bl_ui -> bl_avatar -> bl_camera -> bl_context
```

## Pola modul

```lua
local modname = core.get_current_modname()
local modpath = core.get_modpath(modname)

berry = rawget(_G, "berry") or {}

dofile(modpath .. "/api.lua")
dofile(modpath .. "/logic.lua")
```

`init.lua` harus menjadi loader, bukan tempat seluruh logika.

## Pemeriksaan boot

`bl_finalize` harus memvalidasi:

- API version cocok.
- Dependency penting hadir.
- Registry tidak memiliki ID duplikat.
- Format version didukung.
- Setting berbahaya tidak bertentangan dengan profil server.
- Semua migration telah dijalankan.
