# Urutan Konfigurasi

Prioritas dari terendah ke tertinggi:

1. Default di `settingtypes.txt`.
2. Preset BerryLantie.
3. `minetest.conf` global.
4. Konfigurasi world/server.
5. Override command-line/host.
6. Policy runtime administrator yang eksplisit.

`berry.settings.get_effective(name)` mengembalikan nilai beserta sumbernya.

```lua
local value, source = berry.settings.get_effective("berry_enable_tnt")
```

Setting yang mengubah struktur data harus hanya berlaku pada startup atau melalui migration procedure.
