# Inventory dan Skala Objek

Inventory menyimpan referensi, bukan ukuran dunia.

Metadata contoh:

```lua
{
    inventory_footprint = {x = 1, y = 1},
    wield_scale = 0.15,
    world_footprint = {x = 16, y = 1, z = 16},
    placement_type = "furniture",
}
```

Kategori:

1. Item biasa.
2. Large/furniture item: satu slot, world footprint besar.
3. Prefab: objek siap tempat.
4. Blueprint: rencana bangunan/proyek.
5. Construction kit: token proyek dan bill of materials.

Puzzle 16×16 tetap satu item saat dibawa, lalu ditempatkan pada footprint 16×16 atau skala yang ditentukan asset.
