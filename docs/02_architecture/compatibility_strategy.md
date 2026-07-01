# Strategi Kompatibilitas

## Tujuan

Menggunakan konten Minetest Game/Mineclonia selama transisi tanpa menjadikan API mereka kontrak inti BerryLantie.

## Pola adapter

```lua
berry.compat.material.alias("wood", "mcl_core:wood")
berry.compat.item.alias("berry:torch", "mcl_torches:torch")
```

Domain code memanggil `berry.material.resolve("wood")`, bukan hardcode upstream ID.

## Tingkatan

1. **Alias**: satu ID dipetakan langsung.
2. **Wrapper**: API legacy diterjemahkan.
3. **Behavior adapter**: perbedaan lifecycle ditangani.
4. **Migration**: data lama dikonversi permanen.
5. **Deprecation**: adapter dihentikan setelah masa dukungan.

Vendor upstream dianggap read-only. Perubahan ditempatkan di `patches/` atau `bl_compat`.
