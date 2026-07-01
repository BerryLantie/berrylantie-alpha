# Signature dan Keamanan Format

## Wajib

- content hash per file;
- ukuran uncompressed maksimum;
- batas jumlah file;
- path normalization;
- MIME/type validation;
- archive bomb protection;
- parser tanpa eksekusi kode untuk format data.

## Signature optional

Publisher/server dapat menandatangani manifest dan checksums. Signature membuktikan integritas/publisher, bukan otomatis membuat konten aman.

`blmod` memerlukan permission declaration dan tidak boleh mendapat akses filesystem/network arbitrary tanpa kebijakan host.
