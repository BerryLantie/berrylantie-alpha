# Data Migrations - BerryLantie

Panduan migrasi data antar versi untuk profile, quest, dan struktur.

---

## Profile Schema Migration

### v1 → v2

Jika menambah field baru (contoh: `town_tokens`):

```lua
-- mods/berry_profile/migrations/v1_to_v2.lua
local function migrate_v1_to_v2(profile)
    if not profile.town_tokens then
        profile.town_tokens = 0
    end
    if not profile.cosmetic_preferences then
        profile.cosmetic_preferences = {}
    end
    return profile
end

return migrate_v1_to_v2
```

Migration dijalankan saat load bila `schema_version < 2`.

---

## Quest Progress Migration

### v1 → v2

Tambah objective baru atau ubah struktur rewards:

```lua
-- mods/berry_quest/migrations/v1_to_v2.lua
local function migrate_quest_progress(progress)
    for _, quest in pairs(progress.completed_quests) do
        if not quest.objectives_progress then
            quest.objectives_progress = {}
        end
    end
    return progress
end

return migrate_quest_progress
```

---

## Structure Data Migration

### Scaffolding anchor update

Jika sistem support berubah:

```lua
-- mods/berry_structure/migrations/scaffold_support_v1_to_v2.lua
local function migrate_support_data(anchor_data)
    if anchor_data.version == 1 then
        -- Add propagation field
        anchor_data.propagation_enabled = true
        anchor_data.version = 2
    end
    return anchor_data
end
```

---

## World Data Migration

### Legacy parcels

Untuk parcel yang belum ada metadata ownership:

```lua
-- Scan parcel area, assign default ownership to builder
-- Gunakan mapblock iterator, batch process
```

---

## Migration Best Practices

1. **Always backup** - Copy old data sebelum migrasi
2. **Version stamp** - Setiap profile/quest punya `schema_version`
3. **Graceful fallback** - Data corruption tidak crash game
4. **Server authoritative** - Migrasi diproses server-side
5. **Log migration** - Catat perubahan di `debug.txt`

---

## .bacc Import Notes

`.bacc` import diperlakukan sebagai **patch**, bukan replace penuh.

Yang diperbolehkan:
- `display_name`
- `hearth_xp`
- `town_trust`
- Cosmetics

Yang ditolak/expired:
- `profile_id` (server overwrite)
- Permission
- Ownership
- Quest authority
- Anchor placement