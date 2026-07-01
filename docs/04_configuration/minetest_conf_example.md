# `minetest.conf.example`

File example menyediakan nilai rekomendasi tetapi seluruh baris opsional dikomentari. Template lengkap tersedia di `config_templates/minetest.conf.example`.

Administrator dapat memulai dari preset:

```ini
berry_preset = cozy
```

Lalu override satuan:

```ini
berry_allow_asset_export = false
berry_default_trace_privacy = friend3
```

Jangan memecah konfigurasi menjadi file custom tanpa loader yang jelas. Luanti tetap membaca `minetest.conf`; file domain tambahan hanya boleh menjadi layer BerryLantie yang terdokumentasi.
