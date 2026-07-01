# BerryLantie Documentation

**BerryLantie** adalah rancangan standalone game dan creator platform di atas Luanti. Dunia utamanya, **BerryHearth**, menggabungkan sandbox voxel bebas, simulasi kehidupan sosial, kepemilikan wilayah, hewan dengan status dan izin, serta perangkat kreator seperti canvas, sculpting, woodworking, clothing, blueprint, dan active crafting.

Dokumentasi ini mendefinisikan arsitektur, struktur proyek, API usulan, format aset, konfigurasi, sistem gameplay, keamanan, migrasi dari Minetest Game/Mineclonia, contoh implementasi, dan strategi pengujian.

> Status: **design specification / implementation blueprint**. Nama API `berry.*` di dokumen ini merupakan API BerryLantie yang diusulkan, bukan API bawaan Luanti.

## Mulai membaca

1. [Visi produk](00_overview/vision.md)
2. [Arsitektur sistem](02_architecture/system_overview.md)
3. [Tree proyek](03_project_tree/monorepo_tree.md)
4. [Konfigurasi](04_configuration/README.md)
5. [API BerryLantie](05_api/README.md)
6. [Format aset](06_data_formats/README.md)
7. [Sistem gameplay](07_gameplay/README.md)
8. [Creator systems](08_creator_systems/README.md)
9. [UI/UX](09_ui_ux/README.md)
10. [Migrasi](11_compatibility_migration/README.md)

## Prinsip penting

- **Server authoritative** untuk kepemilikan, izin, inventory, transaksi, dan perubahan dunia.
- **Consent first** untuk interaksi fisik, pelacakan, pembangunan bersama, dan akses properti.
- **Ukuran inventory tidak sama dengan ukuran dunia**; satu item dapat mewakili furnitur atau proyek besar.
- **Bangunan besar adalah blueprint/proyek konstruksi**, bukan satu node raksasa.
- **Sistem dan konten dipisahkan** agar fitur dapat berkembang tanpa mengunci game pada Mineclonia.
- **Satu namespace API:** `berry.*`.
- **Format ber-versi, dapat dimigrasikan, dan aman terhadap konten buatan pengguna.**

## Layout paket ini

```text
BerryLantie-docs/
├── 00_overview/
├── 01_getting_started/
├── 02_architecture/
├── 03_project_tree/
├── 04_configuration/
├── 05_api/
├── 06_data_formats/
├── 07_gameplay/
├── 08_creator_systems/
├── 09_ui_ux/
├── 10_content/
├── 11_compatibility_migration/
├── 12_security/
├── 13_testing/
├── 14_examples/
├── 15_reference/
├── config_templates/
├── legacy/
├── book.toml
└── SUMMARY.md
```
