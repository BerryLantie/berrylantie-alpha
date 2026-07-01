# `settingtypes.txt`

File ini mendefinisikan tipe, default, enum, dan rentang. Semua setting BerryLantie memakai prefix `berry_`.

Kategori:

- core gameplay;
- world/building;
- property/access;
- social/consent;
- animals;
- creator;
- UI/camera;
- performance;
- safety/moderation;
- compatibility.

Template lengkap tersedia di `config_templates/settingtypes.txt`.

## Aturan

- Nama setting tidak boleh diubah setelah rilis stabil tanpa alias/migrasi.
- Enum baru ditambahkan secara backward-compatible.
- Server-critical settings dibaca saat startup dan diberi komentar.
- Nilai float boundary disimpan dalam satuan node.
- Setting eksperimen diberi prefix `berry_experimental_`.
