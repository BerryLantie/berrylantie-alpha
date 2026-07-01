# Budget Performa

## Server tick

- Tidak ada full-world scan pada globalstep.
- Spatial query memakai mapblock, AreaStore, atau index domain.
- ActiveCraft hanya update sesi aktif.
- Animal AI memakai staggered updates dan distance tiers.
- Audit ditulis batch/asinkron bila aman.

## UGC

- Batas texture per asset.
- Batas triangle dan collision complexity.
- LOD wajib untuk smooth asset besar.
- Deduplikasi berbasis content hash.
- Quota per pemain/server.

## UI

- Inventory 100×100 adalah logical grid dengan viewport kecil.
- Search dan pagination dilakukan incremental.
- Creator preview menggunakan resolusi adaptif.

## Target awal

Target numerik harus diuji per perangkat, tetapi proyek menetapkan budget relatif: core gameplay tidak boleh memburuk secara linear terhadap total jumlah parcel/asset dunia; biaya harus mengikuti area aktif dan pemain online.
