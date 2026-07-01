# Versioning Format

- `format_version`: versi container/payload.
- `schema_version`: versi record atau manifest.
- `asset_version`: versi karya kreator.
- `revision`: perubahan mutable server-side.

Perubahan breaking menaikkan major format. Converter harus dapat membaca beberapa versi lama yang didukung dan menghasilkan versi terbaru tanpa merusak original.

CLI contoh:

```bash
berryasset inspect house.blb
berryasset migrate house.blb --to 2 --output house-v2.blb
berryasset validate house-v2.blb
```
