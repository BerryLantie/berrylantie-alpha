# Kebutuhan

## Runtime

- Luanti versi minimum yang diputuskan proyek; konfigurasi awal menargetkan **5.8+**, sementara fitur media/model tertentu boleh diberi feature gate untuk versi lebih baru.
- LuaJIT direkomendasikan bila build Luanti menyediakannya.
- SQLite cukup untuk singleplayer dan server kecil.

## Pengembangan

- Git.
- Python 3 untuk asset build, lint, migrasi, dan packaging.
- Blender untuk model/rig/animation sumber.
- Image editor untuk UI dan texture.
- Optional: mdBook untuk membangun dokumentasi ini.

## Konvensi path

```text
<luanti>/games/berrylantie/
<luanti>/worlds/<world>/
<luanti>/mods/             # hanya untuk mod eksternal, bukan core BerryLantie
```

## Budget awal

- Core mods harus dapat boot tanpa creator pack berat.
- Dynamic custom assets diberi quota per server dan per pemain.
- Tidak ada proses blocking besar pada globalstep.
